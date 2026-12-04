
import os
from pathlib import Path
from dotenv import load_dotenv # type: ignore

BASE_DIR = Path(__file__).resolve().parents[2]
ENV_FILE = BASE_DIR / ".env"

load_dotenv(ENV_FILE, override=True)


class Settings:
    APP_NAME = "TripMate Backend"
    APP_VERSION = "1.0.0"

    SUPABASE_URL = os.getenv("SUPABASE_URL", "").strip()
    SUPABASE_KEY = os.getenv("SUPABASE_KEY", "").strip()

    SUPABASE_SERVICE_ROLE_KEY = os.getenv(
    "SUPABASE_SERVICE_ROLE_KEY", ""
    ).strip()
    
    GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "").strip()
    GEMINI_MODEL = os.getenv(
        "GEMINI_MODEL",
        "gemini-2.5-flash",
    ).strip()

    GEMINI_IMAGE_MODEL = os.getenv(
    "GEMINI_IMAGE_MODEL",
    "gemini-3.1-flash-image",
    ).strip()

    SUPABASE_STORAGE_BUCKET = os.getenv(
        "SUPABASE_STORAGE_BUCKET",
        "destination-images",
    ).strip()


settings = Settings()

print("Environment file found:", ENV_FILE.exists())
print("Supabase URL configured:", bool(settings.SUPABASE_URL))
print("Supabase key configured:", bool(settings.SUPABASE_KEY))
print("Gemini key configured:", bool(settings.GEMINI_API_KEY))
print("Gemini model configured:", bool(settings.GEMINI_MODEL))
