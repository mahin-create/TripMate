
import logging

from fastapi import Depends, HTTPException # type: ignore
from fastapi.security import ( # type: ignore
    HTTPBearer,
    HTTPAuthorizationCredentials,
)
from supabase import create_client # type: ignore

from app.core.config import settings

logger = logging.getLogger(__name__)

security = HTTPBearer()


def get_authenticated_supabase(
    credentials: HTTPAuthorizationCredentials = Depends(security),
):
    if not settings.SUPABASE_URL or not settings.SUPABASE_KEY:
        raise HTTPException(
            status_code=500,
            detail="Supabase configuration is missing",
        )

    token = credentials.credentials

    try:
        supabase = create_client(
            settings.SUPABASE_URL,
            settings.SUPABASE_KEY,
        )

        user_response = supabase.auth.get_user(token)

        if not user_response.user:
            raise HTTPException(
                status_code=401,
                detail="Invalid authentication token",
            )

        supabase.postgrest.auth(token)

        return {
            "supabase": supabase,
            "user_id": user_response.user.id,
        }

    except HTTPException:
        raise

    except Exception as e:
        # Log the actual error, but never log the access token.
        logger.exception(
            "Supabase authentication failed: %s",
            type(e).__name__,
        )

        raise HTTPException(
            status_code=401,
            detail="Authentication failed. Check backend terminal.",
        )
