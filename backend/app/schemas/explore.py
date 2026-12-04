
from pydantic import BaseModel, Field


class ExploreRequest(BaseModel):
    prompt: str = Field(
        min_length=5,
        max_length=1000,
        description="Natural language destination discovery prompt",
    )


class ExploreDestination(BaseModel):
    id: str
    name: str
    district: str
    state: str
    description: str
    destination_type: list[str]
    attractions: list[str]
    best_time_to_visit: str
    recommended_duration: str
    estimated_budget: str
    maps_query: str


class ExploreResponse(BaseModel):
    success: bool
    region: str
    interpreted_interests: list[str]
    destinations: list[ExploreDestination]
