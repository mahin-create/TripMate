
from google import genai

from app.core.config import settings


import json
from datetime import date

from google.genai import types

from app.schemas.itinerary import ItineraryResponse

from app.schemas.itinerary import ItineraryResponse, ItineraryDay

from app.schemas.itinerary import Activity

def get_gemini_client():
    if not settings.GEMINI_API_KEY:
        raise RuntimeError("Gemini API key is not configured")

    return genai.Client(
        api_key=settings.GEMINI_API_KEY
    )

def generate_ai_text(prompt: str) -> str:
    client = get_gemini_client()

    response = client.models.generate_content(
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
- Include morning, afternoon and evening activities.
- Keep recommendations appropriate for the travellers and interests.
- Make the estimated costs realistic and in INR.
- Consider the entire trip budget, not just one day.
- Include transport, food, accommodation and activities in estimates
  where reasonably possible.
- Do not claim prices or opening hours are live verified.
- If information is uncertain, state that estimates should be checked.
- Avoid inventing exact bookings or availability.
- Return a complete structured itinerary.
"""

    response = client.models.generate_content(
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
- Include morning, afternoon and evening activities.
- Return the correct day number and date.
- Personalize activities according to interests and feedback.
- Use realistic estimated costs in INR.
- Keep activities practical and geographically sensible.
- Do not generate additional days.
- Do not claim prices or opening hours are live verified.
- Return valid structured JSON matching the requested schema.
"""

    response = client.models.generate_content(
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
- Do not return a full day or multiple activities.
- Avoid duplicating the current activity.
- Make the activity practical for the destination.
- Include realistic estimated cost in INR.
- Return valid JSON matching the Activity schema.
- Do not claim live availability or verified prices.
"""

    response = client.models.generate_content(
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