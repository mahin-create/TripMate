
import logging

from fastapi import APIRouter, Depends, HTTPException # type: ignore
from pydantic import BaseModel, Field

from app.api.dependencies import get_authenticated_supabase
from app.services.gemini_service import generate_ai_text

from datetime import date

from app.schemas.itinerary import (
    ItineraryRequest,
    ItineraryResponse,
    ItineraryDay,
    RegenerateDayRequest,
    RegenerateActivityRequest,
    Activity,
)

from app.services.gemini_service import (
    generate_itinerary,
    generate_itinerary_day,
    regenerate_activity,
)

logger = logging.getLogger(__name__)

router = APIRouter(
    prefix="/api/ai",
    tags=["Travel Planner"],
)


class AITextRequest(BaseModel):
    prompt: str = Field(min_length=5, max_length=1000)


@router.post("/test")
def test_gemini(
    request: AITextRequest,
    auth=Depends(get_authenticated_supabase),
):
    try:
        answer = generate_ai_text(request.prompt)

        return {
            "success": True,
            "user_id": auth["user_id"],
            "answer": answer,
        }

    except Exception as e:
        logger.exception("Gemini API call failed: %s", type(e).__name__)

        raise HTTPException(
            status_code=502,
            detail="Gemini request failed. Check backend terminal logs.",
        )


@router.post(
    "/generate-itinerary",
    response_model=ItineraryResponse,
)
def generate_trip_itinerary(
    request: ItineraryRequest,
    auth=Depends(get_authenticated_supabase),
):
    try:
        start = date.fromisoformat(request.start_date)
        end = date.fromisoformat(request.end_date)

        if end < start:
            raise HTTPException(
                status_code=400,
                detail="End date must be on or after start date.",
            )

        if (end - start).days > 30:
            raise HTTPException(
                status_code=400,
                detail="For now, itinerary generation supports trips up to 31 days.",
            )

        itinerary = generate_itinerary(
            request.model_dump()
        )

        return itinerary

    except HTTPException:
        raise

    except Exception as e:
        logger.exception(
            "Itinerary generation failed: %s",
            type(e).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="AI itinerary generation failed. Check backend logs.",
        )

@router.post(
    "/regenerate-day",
    response_model=ItineraryDay,
)
def regenerate_itinerary_day(
    request: RegenerateDayRequest,
    auth=Depends(get_authenticated_supabase),
):
    try:
        regenerated_day = generate_itinerary_day(
            request.model_dump()
        )

        return regenerated_day

    except Exception as e:
        logger.exception(
            "Single-day itinerary regeneration failed: %s",
            type(e).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="Day regeneration failed. Check backend logs.",
        )

@router.post(
    "/regenerate-activity",
    response_model=Activity,
)
def regenerate_trip_activity(
    request: RegenerateActivityRequest,
    auth=Depends(get_authenticated_supabase),
):
    try:
        activity = regenerate_activity(
            request.model_dump()
        )

        return activity

    except Exception as e:
        logger.exception(
            "Activity regeneration failed: %s",
            type(e).__name__,
        )

        raise HTTPException(
            status_code=502,
            detail="Activity regeneration failed. Check backend logs.",
        )