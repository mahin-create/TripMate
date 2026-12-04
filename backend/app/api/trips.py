
from datetime import date
from typing import List

from fastapi import APIRouter, Depends, HTTPException # type: ignore
from pydantic import BaseModel, Field # type: ignore

from app.api.dependencies import get_authenticated_supabase

router = APIRouter(
    prefix="/api/trips",
    tags=["Trips"],
)


class TripCreate(BaseModel):
    starting_location: str
    destination: str
    start_date: date
    end_date: date
    travellers: int = Field(gt=0)
    budget: float = Field(gt=0)
    transport: str
    accommodation: str
    travel_type: str
    interests: List[str] = Field(default_factory=list)

@router.get("/")
def get_my_trips(auth=Depends(get_authenticated_supabase)):
    supabase = auth["supabase"]
    user_id = auth["user_id"]

    try:
        response = (
            supabase.table("trips")
            .select("*")
            .eq("user_id", user_id)
            .order("created_at", desc=True)
            .execute()
        )

        return {
            "success": True,
             "data": response.data,
        }

    except Exception:
        raise HTTPException(
            status_code=500,
            detail="Unable to retrieve trips",
        )


@router.post("/")
def create_trip(
    trip: TripCreate,
    auth=Depends(get_authenticated_supabase),
):
    supabase = auth["supabase"]
    user_id = auth["user_id"]

    if trip.end_date < trip.start_date:
        raise HTTPException(
            status_code=400,
            detail="End date cannot be before start date",
        )

    try:
        trip_data = trip.model_dump(mode="json")
        trip_data["user_id"] = user_id

        response = (
            supabase.table("trips")
            .insert(trip_data)
            .execute()
        )

        return {
            "success": True,
            "message": "Trip created successfully",
            "data": response.data,
        }

    except Exception:
        raise HTTPException(
            status_code=500,
            detail="Unable to create trip",
        )
