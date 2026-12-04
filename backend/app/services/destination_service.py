import json
import re
import os
from datetime import datetime, timezone

from dotenv import load_dotenv # type: ignore
from supabase import create_client  # type: ignore
from google import genai
from google.genai import types

from app.core.config import settings

load_dotenv()



class DestinationService:

    def __init__(self):

        if not settings.SUPABASE_URL:
            raise RuntimeError(
                "Supabase URL is not configured"
            )

        if not settings.SUPABASE_SERVICE_ROLE_KEY:
            raise RuntimeError(
                "Supabase server-side privileged key is not configured"
            )

        self.supabase = create_client(
            settings.SUPABASE_URL,
            settings.SUPABASE_SERVICE_ROLE_KEY,
        )

        self.gemini = genai.Client(
            api_key=settings.GEMINI_API_KEY
        )

        self.model = settings.GEMINI_MODEL

    @staticmethod
    def make_slug(name: str):
        return re.sub(
            r"[^a-z0-9]+",
            "-",
            name.lower()
        ).strip("-")

    def generate_destinations(self, region, category):
        prompt = f"""
        Recommend 10 real travel destinations.

        Region: {region}
        Category: {category}

        Return JSON containing a destinations array.

        Each destination must include:
        name, location, country, region, category,
        description, popularity_score, recommendation_score.

        Only recommend real places.
        Do not invent image URLs, coordinates, prices,
        or verified popularity statistics.

        popularity_score is an approximate recommendation
        ranking from 1 to 100, not real-time popularity.
        """

        schema = {
            "type": "OBJECT",
            "properties": {
                "destinations": {
                    "type": "ARRAY",
                    "items": {
                        "type": "OBJECT",
                        "properties": {
                            "name": {"type": "STRING"},
                            "location": {"type": "STRING"},
                            "country": {"type": "STRING"},
                            "region": {"type": "STRING"},
                            "category": {"type": "STRING"},
                            "description": {"type": "STRING"},
                            "popularity_score": {"type": "INTEGER"},
                            "recommendation_score": {"type": "INTEGER"}
                        },
                        "required": [
                            "name",
                            "location",
                            "country",
                            "region",
                            "category",
                            "description",
                            "popularity_score",
                            "recommendation_score"
                        ]
                    }
                }
            },
            "required": ["destinations"]
        }

        response = self.gemini.models.generate_content(
            model=self.model,
            contents=prompt,
            config=types.GenerateContentConfig(
                response_mime_type="application/json",
                response_schema=schema,
                temperature=0.4,
            ),
        )

        data = json.loads(response.text)

        results = []

        for item in data["destinations"]:
            name = item["name"].strip()

            results.append({
                "slug": self.make_slug(item["region"] + "-" + name),
                "name": name,
                "location": item["location"],
                "country": item["country"],
                "region": item["region"],
                "category": item["category"],
                "description": item["description"],
                "image_url": None,
                "popularity_score": max(0, min(100, item["popularity_score"])),
                "recommendation_score": max(0, min(100, item["recommendation_score"])),
                "source": "gemini",
                "updated_at": datetime.now(timezone.utc).isoformat(),
            })

        return results

    async def get_popular_destinations(
        self,
        region: str,
        category: str,
        limit: int,
    ):
        query = (
            self.supabase.table("destinations")
            .select("*")
            .eq("region", region)
            .order("popularity_score", desc=True)
            .limit(limit)
        )

        if category.lower() != "all":
            query = query.eq("category", category)

        cached = query.execute().data or []

        if cached:
            return {
                "source": "supabase",
                "destinations": cached,
            }

        generated = self.generate_destinations(region, category)

        if generated:
            self.supabase.table("destinations").upsert(
                generated,
                on_conflict="slug",
            ).execute()

        return {
            "source": "gemini",
            "destinations": generated[:limit],
        }