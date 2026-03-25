from urllib.parse import urlencode

import httpx
from fastapi import APIRouter, HTTPException, Query

from .config import get_settings
from .models import GoogleCallbackResponse, GoogleStartResponse, IntegrationConnectionCreate
from .repositories import pop_oauth_state, save_oauth_state, upsert_google_connection
from .security import TokenCipher, generate_state_token


GOOGLE_AUTH_URL = "https://accounts.google.com/o/oauth2/v2/auth"
GOOGLE_TOKEN_URL = "https://oauth2.googleapis.com/token"
GOOGLE_USERINFO_URL = "https://openidconnect.googleapis.com/v1/userinfo"
GOOGLE_SCOPES = [
    "openid",
    "https://www.googleapis.com/auth/userinfo.email",
    "https://www.googleapis.com/auth/userinfo.profile",
    "https://www.googleapis.com/auth/gmail.readonly",
    "https://www.googleapis.com/auth/calendar.events",
    "https://www.googleapis.com/auth/calendar.calendarlist.readonly",
]

router = APIRouter(prefix="/auth/google", tags=["google-auth"])


@router.get("/start", response_model=GoogleStartResponse)
def google_auth_start(
    user_id: str = Query(..., min_length=1),
    environment_id: str = Query(..., min_length=1),
) -> GoogleStartResponse:
    settings = get_settings()
    state = generate_state_token()

    save_oauth_state(
        state,
        {
            "user_id": user_id,
            "environment_id": environment_id,
            "provider": "google",
            "scopes": GOOGLE_SCOPES,
        },
    )

    query = urlencode(
        {
            "client_id": settings.google_oauth_client_id,
            "redirect_uri": settings.google_oauth_redirect_uri,
            "response_type": "code",
            "access_type": "offline",
            "include_granted_scopes": "true",
            "prompt": "consent",
            "scope": " ".join(GOOGLE_SCOPES),
            "state": state,
        }
    )
    return GoogleStartResponse(authorization_url=f"{GOOGLE_AUTH_URL}?{query}", state=state)


@router.get("/callback", response_model=GoogleCallbackResponse)
async def google_auth_callback(
    code: str = Query(..., min_length=1),
    state: str = Query(..., min_length=1),
) -> GoogleCallbackResponse:
    settings = get_settings()
    state_record = pop_oauth_state(state)
    if state_record is None:
        raise HTTPException(status_code=400, detail="Invalid or expired OAuth state.")

    async with httpx.AsyncClient(timeout=20.0) as client:
        token_response = await client.post(
            GOOGLE_TOKEN_URL,
            data={
                "code": code,
                "client_id": settings.google_oauth_client_id,
                "client_secret": settings.google_oauth_client_secret,
                "redirect_uri": settings.google_oauth_redirect_uri,
                "grant_type": "authorization_code",
            },
            headers={"Accept": "application/json"},
        )

        if token_response.status_code >= 400:
            raise HTTPException(status_code=400, detail="Google token exchange failed.")

        token_payload = token_response.json()
        access_token = token_payload.get("access_token")
        if not access_token:
            raise HTTPException(status_code=400, detail="Google access token missing.")

        userinfo_response = await client.get(
            GOOGLE_USERINFO_URL,
            headers={"Authorization": f"Bearer {access_token}"},
        )
        if userinfo_response.status_code >= 400:
            raise HTTPException(status_code=400, detail="Google userinfo fetch failed.")

    userinfo = userinfo_response.json()
    cipher = TokenCipher(settings.token_encryption_key)
    encrypted_tokens = cipher.encrypt_json(token_payload)

    connection = IntegrationConnectionCreate(
        user_id=state_record["user_id"],
        environment_id=state_record["environment_id"],
        provider="google",
        scopes=state_record["scopes"],
        encrypted_tokens=encrypted_tokens,
        external_account_email=userinfo.get("email"),
        external_account_subject=userinfo.get("sub"),
        metadata={
            "token_type": token_payload.get("token_type"),
            "expiry_date": token_payload.get("expires_in"),
        },
    )
    upsert_google_connection(connection)

    return GoogleCallbackResponse(
        status="connected",
        provider="google",
        email=userinfo.get("email"),
        environment_id=state_record["environment_id"],
    )
