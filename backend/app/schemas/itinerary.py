
from pydantic import BaseModel, Field
from typing import Literal


class ItineraryRequest(BaseModel):
    starting_location: str = Field(min_length=2, max_length=100)
    destination: str = Field(min_length=2, max_length=100)
    start_date: str
    end_date: str
    travellers: int = Field(gt=0, le=50)
    budget: float = Field(gt=0)
    transport: str
    accommodation: str
    travel_type: str
    interests: list[str] = []


class Activity(BaseModel):
    time: str
    title: str
    description: str
    estimated_cost: float


class ItineraryDay(BaseModel):
    day: int
    date: str
    title: str
    morning: list[Activity]
    afternoon: list[Activity]
    evening: list[Activity]
    estimated_daily_cost: float


class ItineraryResponse(BaseModel):
    destination: str
    trip_summary: str
    total_estimated_cost: float
    budget_note: str
    travel_tips: list[str]
    days: list[ItineraryDay]

class RegenerateDayRequest(BaseModel):
    starting_location: str
    destination: str
    date: str
    day: int = Field(gt=0)
    travellers: int = Field(gt=0, le=50)
    budget: float = Field(gt=0)
    transport: str
    accommodation: str
    travel_type: str
    interests: list[str] = []
    feedback: str = ""

class RegenerateActivityRequest(BaseModel):
    starting_location: str
    destination: str
    date: str
    day: int = Field(gt=0)

    period: Literal["morning", "afternoon", "evening"]
    activity_index: int = Field(ge=0)

    travellers: int = Field(gt=0, le=50)
    budget: float = Field(gt=0)
    transport: str
    accommodation: str
    travel_type: str
    interests: list[str] = []

    current_activity: dict
    feedback: str = ""