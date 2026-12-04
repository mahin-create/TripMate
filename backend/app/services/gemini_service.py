
import json
import logging
import time

from google import genai
from google.genai import types
from google.genai.errors import ServerError

from app.core.config import settings
from app.schemas.itinerary import (
    ItineraryResponse,
    ItineraryDay,
    Activity,
)

logger = logging.getLogger(__name__)


class GeminiUnavailableError(Exception):
    """Raised when Gemini remains temporarily unavailable after retries."""


def get_gemini_client():
    if not settings.GEMINI_API_KEY:
        raise RuntimeError("Gemini API key is not configured")

    return genai.Client(
        api_key=settings.GEMINI_API_KEY
    )


def generate_with_retry(client, **kwargs):
    max_attempts = 3

    for attempt in range(max_attempts):
        try:
            return client.models.generate_content(**kwargs)

        except ServerError as error:
            status_code = getattr(
                error,
                "code",
                getattr(error, "status_code", None),
            )

            # Retry only temporary server errors.
            if status_code not in (500, 502, 503, 504):
                raise

            if attempt == max_attempts - 1:
                logger.error(
                    "Gemini unavailable after %s attempts",
                    max_attempts,
                )
                raise GeminiUnavailableError(
                    "Gemini is temporarily unavailable"
                ) from error

            delay = 2 ** attempt

            logger.warning(
                "Gemini returned %s. Retrying in %s seconds "
                "(attempt %s/%s)",
                status_code,
                delay,
                attempt + 1,
                max_attempts,
            )

            time.sleep(delay)


def generate_ai_text(prompt: str) -> str:
    client = get_gemini_client()

    response = generate_with_retry(
        client,
        model=settings.GEMINI_MODEL,
        contents=prompt,
    )

    if not response.text:
        raise RuntimeError("Gemini returned an empty response")

    return response.text


def generate_itinerary(data: dict) -> dict:
    client = get_gemini_client()

    prompt = f"""
You are an experienced travel itinerary planner.

Create a practical, personalized itinerary using these details:

Starting location: {data['starting_location']}
Destination: {data['destination']}
Start date: {data['start_date']}
End date: {data['end_date']}
Travellers: {data['travellers']}
Total budget in INR: {data['budget']}
Transport preference: {data['transport']}
Accommodation preference: {data['accommodation']}
Travel type: {data['travel_type']}
Interests: {', '.join(data['interests'])}

Requirements:
- Create one itinerary entry for each trip date.
- Include at least one activity in each morning, afternoon and evening list.
- Every day must include a breakfast recommendation in the morning,
  a lunch recommendation in the afternoon, and a dinner recommendation
  in the evening. Explicitly start each meal activity title with
  "Breakfast:", "Lunch:", or "Dinner:" so travellers can identify it.
- Include realistic meal costs in the activity estimates and total budget.
- Keep recommendations appropriate for the travellers and interests.
- Make estimated costs realistic and in INR.
- Consider the entire trip budget.
- Accommodation is only a preference for planning. Do not claim that a hotel
  was searched, selected, reserved, or booked; travellers must arrange it.
- Do not claim prices or opening hours are live verified.
- Return a complete structured itinerary.
"""

    response = generate_with_retry(
        client,
        model=settings.GEMINI_MODEL,
        contents=prompt,
        config=types.GenerateContentConfig(
            response_mime_type="application/json",
            response_schema=ItineraryResponse,
        ),
    )

    if not response.text:
        raise RuntimeError("Gemini returned an empty itinerary")

    return json.loads(response.text)


def generate_itinerary_day(data: dict) -> dict:
    client = get_gemini_client()

    prompt = f"""
You are an experienced travel itinerary planner.

Regenerate ONLY the requested day of an existing trip.

Trip starting location: {data['starting_location']}
Destination: {data['destination']}
Date: {data['date']}
Day number: {data['day']}
Travellers: {data['travellers']}
Budget: INR {data['budget']}
Transport: {data['transport']}
Accommodation: {data['accommodation']}
Travel type: {data['travel_type']}
Interests: {', '.join(data.get('interests', []))}
User feedback: {data.get('feedback', '')}

Requirements:
- Generate only this one day.
- Include at least one activity in each morning, afternoon and evening list.
- Include a breakfast recommendation in the morning, a lunch recommendation
  in the afternoon, and a dinner recommendation in the evening. Explicitly
  start each meal activity title with "Breakfast:", "Lunch:", or "Dinner:".
- Include realistic meal costs in the activity estimates.
- Return the correct day number and date.
- Personalize activities according to interests and feedback.
- Use realistic estimated costs in INR.
- Keep activities practical and geographically sensible.
- Accommodation is only a planning preference. Do not claim a hotel was
  searched, selected, reserved, or booked; travellers must arrange it.
- Do not generate additional days.
- Do not claim prices or opening hours are live verified.
- Return valid structured JSON matching the requested schema.
"""

    response = generate_with_retry(
        client,
        model=settings.GEMINI_MODEL,
        contents=prompt,
        config=types.GenerateContentConfig(
            response_mime_type="application/json",
            response_schema=ItineraryDay,
        ),
    )

    if not response.text:
        raise RuntimeError("Gemini returned an empty day itinerary")

    return json.loads(response.text)


def regenerate_activity(data: dict) -> dict:
    client = get_gemini_client()

    prompt = f"""
You are an experienced travel itinerary planner.

Regenerate ONLY ONE travel activity.

Starting location: {data['starting_location']}
Destination: {data['destination']}
Date: {data['date']}
Day number: {data['day']}
Period: {data['period']}
Travellers: {data['travellers']}
Budget INR: {data['budget']}
Transport: {data['transport']}
Accommodation: {data['accommodation']}
Travel type: {data['travel_type']}
Interests: {', '.join(data.get('interests', []))}

Current activity:
{json.dumps(data['current_activity'], ensure_ascii=False)}

User feedback:
{data.get('feedback', '')}

Requirements:
- Suggest exactly one replacement activity.
- Keep it suitable for the specified time period.
- If the current activity is breakfast, lunch, or dinner, suggest a
  replacement meal of the same type instead of a sightseeing activity.
- Do not return a full day or multiple activities.
- Avoid duplicating the current activity.
- Make the activity practical for the destination.
- Include realistic estimated cost in INR.
- Return valid JSON matching the Activity schema.
- Do not claim live availability or verified prices.
"""

    response = generate_with_retry(
        client,
        model=settings.GEMINI_MODEL,
        contents=prompt,
        config=types.GenerateContentConfig(
            response_mime_type="application/json",
            response_schema=Activity,
        ),
    )

    if not response.text:
        raise RuntimeError(
            "Gemini returned an empty activity response"
        )

    return json.loads(response.text)
