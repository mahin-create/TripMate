from pydantic import BaseModel, Field


class Destination(BaseModel):
    slug: str
    name: str
    location: str
    country: str
    region: str
    category: str
    description: str
    image_url: str | None = None
    popularity_score: int = Field(ge=0, le=100)
    recommendation_score: int = Field(ge=0, le=100)
    source: str = "gemini"


class PopularDestinationsResponse(BaseModel):
    source: str
    destinations: list[Destination]