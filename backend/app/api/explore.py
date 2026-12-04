
import json
import logging
import re

from fastapi import APIRouter, Depends, HTTPException # type: ignore
from pydantic import ValidationError

from app.api.dependencies import get_authenticated_supabase
from app.services.gemini_service import generate_ai_text
from app.schemas.explore import (
    ExploreRequest,
    ExploreDestination,
    ExploreResponse,
)

logger = logging.getLogger(__name__)

router = APIRouter(
    prefix="/api/explore",
    tags=["Explore"],
)


def extract_json(text: str) -> dict:
    """
    Extract a JSON object from Gemini's response.
    Supports plain JSON and Markdown code fences.
    """

    if not isinstance(text, str) or not text.strip():
        raise ValueError("Gemini returned an empty response.")

    text = text.strip()

    # Remove Markdown code fences if present.
    text = re.sub(
        r"^```(?:json)?\s*",
        "",
        text,
        flags=re.IGNORECASE,
    )

    text = re.sub(r"\s*```$", "", text)

    start = text.find("{")
    end = text.rfind("}")

    if start == -1 or end == -1 or end < start:
        raise ValueError("Gemini response does not contain JSON.")

    json_text = text[start:end + 1]

    parsed = json.loads(json_text)

    if not isinstance(parsed, dict):
        raise ValueError("Gemini response must be a JSON object.")

    return parsed


@router.post(
    "/search",
    response_model=ExploreResponse,
)
def explore_destinations(
    request: ExploreRequest,
    auth=Depends(get_authenticated_supabase),
):
    try:
        prompt = f"""
You are TripMate AI, a destination discovery assistant.

USER REQUEST:
{request.prompt}

TASK:
Understand the user's request and recommend all relevant real-world
tourist destinations that you can confidently identify.

The user wants destination discovery, not a travel itinerary.

INSTRUCTIONS:

1. Identify the requested region, state, country, or geographic area.
2. Identify the user's interests and preferences.
3. Recommend multiple distinct destinations that genuinely match.
4. Return as many relevant destinations as you can confidently identify.
5. Do not impose an arbitrary fixed number of destinations.
6. Do not invent destinations to increase the result count.
7. Do not return duplicate destinations or alternate spellings
   of the same place.
8. Include popular destinations and lesser-known destinations
   when you are confident they are real and relevant.
9. Keep destination descriptions informative and concise.
10. Include attractions associated with each destination.
11. Provide approximate travel budgets in INR per person.
12. Clearly label budgets as estimates, not verified prices.
13. If information is uncertain or unavailable, say so.
14. Do not invent ratings, visitor statistics, opening hours,
    exact prices, or current conditions.
15. Return only valid JSON.
16. Do not include Markdown, comments, or explanations outside JSON.

RESPONSE FORMAT:

{{
  "region": "Identified region",
  "interpreted_interests": [
    "nature",
    "peaceful",
    "scenic"
  ],
  "destinations": [
    {{
      "id": "unique-lowercase-id",
      "name": "Destination name",
      "district": "District or locality",
      "state": "State",
      "description": "Destination overview",
      "destination_type": [
        "Nature",
        "Hill Station"
      ],
      "attractions": [
        "Attraction 1",
        "Attraction 2"
      ],
      "best_time_to_visit": "Suitable season",
      "recommended_duration": "2-3 days",
      "estimated_budget": "Approximate budget per person",
      "maps_query": "Destination name, district, state"
    }}
  ]
}}

If the prompt refers to a broad region, return destinations from
across that region.

If the prompt refers to a small locality, return destinations
within or reasonably near that locality.

If the prompt is vague, interpret it reasonably and recommend
suitable destinations.

Never claim that your recommendations represent every existing
tourist place in the world or region.
"""

        gemini_result = generate_ai_text(prompt)

        parsed_data = extract_json(gemini_result)

        raw_destinations = parsed_data.get("destinations")

        if not isinstance(raw_destinations, list):
            raise ValueError(
                "Gemini did not return a destinations list."
            )

        if not raw_destinations:
            raise ValueError(
                "Gemini did not identify relevant destinations."
            )

        # Validate every destination individually.
        validated_destinations = []

        seen_ids = set()

        for item in raw_destinations:
            destination = ExploreDestination.model_validate(item)

            normalized_id = destination.id.strip().lower()

            if normalized_id in seen_ids:
                continue

            seen_ids.add(normalized_id)

            validated_destinations.append(destination)

        if not validated_destinations:
            raise ValueError(
                "No valid destinations were returned."
            )

        return ExploreResponse(
            success=True,
            region=parsed_data.get("region", "Unknown"),
            interpreted_interests=parsed_data.get(
                "interpreted_interests",
                [],
            ),
            destinations=validated_destinations,
        )

    except HTTPException:
        raise

    except (json.JSONDecodeError, ValueError, ValidationError):
        logger.exception(
            "Explore response parsing or validation failed."
        )

        raise HTTPException(
            status_code=502,
            detail=(
                "Unable to process destination recommendations. "
                "Please try again."
            ),
        )

    except Exception as e:
        logger.exception(
            "Explore Gemini request failed: %s",
            type(e).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail=(
                "Explore recommendations failed. "
                "Check backend logs."
            ),
        )
