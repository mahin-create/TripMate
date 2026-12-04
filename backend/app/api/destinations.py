from fastapi import APIRouter, Query # type: ignore

from app.schemas.destination import ( # type: ignore
    PopularDestinationsResponse,
)
from app.services.destination_service import (
    DestinationService,
)

router = APIRouter(
    prefix="/destinations",
    tags=["Destinations"],
)

destination_service = DestinationService()


@router.get(
    "/popular",
    response_model=PopularDestinationsResponse,
)
async def get_popular_destinations(
    region: str = Query(default="India"),
    category: str = Query(default="All"),
    limit: int = Query(default=10, ge=1, le=20),
):
    return await destination_service.get_popular_destinations(
        region=region,
        category=category,
        limit=limit,
    )