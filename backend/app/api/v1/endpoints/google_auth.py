"""
Google OAuth2 sign-in endpoint for the backend.
The mobile app sends the Google idToken here; we verify it and return our own JWT.
"""
from datetime import timedelta
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from pydantic import BaseModel
import httpx

from app.api import dependencies
from app.core import security
from app.core.config import settings
from app.models.user import User

router = APIRouter()

GOOGLE_TOKEN_INFO_URL = "https://oauth2.googleapis.com/tokeninfo"


class GoogleAuthRequest(BaseModel):
    id_token: str


def _make_tokens(subject: str) -> dict:
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    return {
        "access_token": security.create_access_token(
            subject, expires_delta=access_token_expires
        ),
        "refresh_token": security.create_refresh_token(subject),
        "token_type": "bearer",
    }


@router.post("/google")
async def google_signin(
    data: GoogleAuthRequest,
    db: Session = Depends(dependencies.get_db),
):
    """
    Verify a Google ID token from the mobile app and return a Hisab JWT.
    Flow:
      1. Mobile app signs in with Google → gets idToken
      2. Mobile app sends idToken here
      3. We verify idToken with Google's tokeninfo endpoint
      4. We create/find the user and return our JWT
    """
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            GOOGLE_TOKEN_INFO_URL,
            params={"id_token": data.id_token},
        )

    if resp.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Google token.",
        )

    token_data = resp.json()

    # Validate audience (must match your Google Client ID)
    expected_client_id = settings.GOOGLE_CLIENT_ID  # add to config
    if token_data.get("aud") != expected_client_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token audience mismatch.",
        )

    google_email: str = token_data.get("email", "")
    google_name: str = token_data.get("name", "")

    if not google_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Could not retrieve email from Google token.",
        )

    # Find or create user
    user = db.query(User).filter(User.email == google_email).first()
    if not user:
        user = User(
            full_name=google_name,
            email=google_email,
            hashed_password=None,  # OAuth users have no password
            is_verified=True,      # Google has verified the email
        )
        db.add(user)
        db.commit()
        db.refresh(user)

    return {
        **_make_tokens(str(user.id)),
        "user": {
            "id": str(user.id),
            "email": user.email,
            "full_name": user.full_name,
        },
    }
