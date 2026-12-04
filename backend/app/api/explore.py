
import json
import logging
import re

from fastapi import APIRouter, Depends, HTTPException # type: ignore
from pydantic import ValidationError

# Keep the authentication import that works in your project.
from app.api.dependencies import get_authenticated_supabase

from app.schemas.explore import ExploreRequest, ExploreResponse
from app.services.gemini_service import (
    generate_ai_text,
    GeminiUnavailableError,
)

router = APIRouter()
logger = logging.getLogger(__name__)


def extract_json(text: str) -> dict:
    """Extract a JSON object from Gemini output."""

    if not text:
        raise ValueError("Gemini returned an empty response")

    text = text.strip()

    # Remove Markdown code fences if present
    text = re.sub(r"```(?:json)?", "", text, flags=re.IGNORECASE)
    text = text.replace("```", "").strip()

    start = text.find("{")
    end = text.rfind("}")

    if start == -1 or end == -1 or end < start:
        raise ValueError("No valid JSON object found")

    parsed = json.loads(text[start:end + 1])

    if not isinstance(parsed, dict):
        raise ValueError("Expected a JSON object")

    return parsed


@router.post("/search", response_model=ExploreResponse)
async def explore_search(
    request: ExploreRequest,
    auth=Depends(get_authenticated_supabase),
):
    try:
        prompt = f"""
You are an expert travel discovery assistant.

The user wants to discover travel destinations based on this request:

"{request.prompt}"

Return ONLY valid JSON.
Do not include Markdown or explanations outside the JSON.

Use exactly this response structure:

{{
    "success": true,
    "region": "Identified region or locations",
    "interpreted_interests": [
        "Interest 1",
        "Interest 2"
    ],
    "destinations": [
        {{
            "id": "unique_destination_id",
            "name": "Destination name",
            "district": "District",
            "state": "State",
            "description": "Brief description of the destination",
            "destination_type": [
                "Nature",
                "Adventure"
            ],
            "attractions": [
                "Attraction 1",
                "Attraction 2"
            ],
            "best_time_to_visit": "Best time to visit",
            "recommended_duration": "2 days",
            "estimated_budget": "₹5000 - ₹8000",
            "maps_query": "Destination, District, State, India"
        }}
    ]
}}

Requirements:
- Interpret the user's natural language prompt.
- Identify the region and travel interests.
- Recommend multiple relevant destinations.
- Avoid duplicate destinations.
- Use realistic destination information.
- Keep destination_type as a list of strings.
- Provide estimated budgets in Indian Rupees.
- Ensure every destination contains all required fields.
- Return valid JSON only.
"""

        ai_response = generate_ai_text(prompt)

        try:
            parsed_response = extract_json(ai_response)
        except (ValueError, json.JSONDecodeError) as error:
            logger.exception("Gemini returned invalid Explore JSON")
            raise HTTPException(
                status_code=502,
                detail="AI returned an invalid response. Please try again.",
            ) from error

        # Validate response using the actual Pydantic schema
        try:
            explore_response = ExploreResponse.model_validate(parsed_response)
        except ValidationError as error:
            logger.exception("Explore response schema validation failed")
            raise HTTPException(
                status_code=502,
                detail="AI response did not match the expected format.",
            ) from error

        # Remove duplicate destinations based on normalized ID
        unique_destinations = []
        seen_ids = set()

        for destination in explore_response.destinations:
            destination_id = destination.id.strip().lower()

            if destination_id not in seen_ids:
                seen_ids.add(destination_id)
                unique_destinations.append(destination)

        explore_response.destinations = unique_destinations

        return explore_response

    except HTTPException:
        raise

    except GeminiUnavailableError as error:
        logger.warning("Gemini Explore service unavailable: %s", error)
        raise HTTPException(
            status_code=503,
            detail=(
                "Travel discovery is temporarily unavailable. "
                "Please try again shortly."
            ),
        ) from error

    except Exception as error:
        logger.exception("Unexpected error in Explore search")
        raise HTTPException(
            status_code=502,
            detail="Unable to generate travel recommendations right now.",
        ) from error
