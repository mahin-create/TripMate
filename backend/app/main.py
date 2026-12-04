
from fastapi import FastAPI # type: ignore
from fastapi.middleware.cors import CORSMiddleware # type: ignore

from app.core.config import settings
from app.api.trips import router as trips_router
from app.api.ai import router as ai_router
from app.api.explore import router as explore_router

app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="Backend API for TripMate",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
async def root():
    return {
        "message": "Welcome to TripMate Backend",
        "status": "running",
    }


@app.get("/api/health")
async def health_check():
    return {
        "success": True,
        "message": "TripMate backend is working",
        "version": settings.APP_VERSION,
    }


app.include_router(trips_router)
app.include_router(ai_router)

app.include_router(
    explore_router,
    prefix="/api/explore",
    tags=["Explore"],
)
