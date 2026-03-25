from functools import lru_cache
from pathlib import Path

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


ROOT_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    app_name: str = "ItRemembers API"
    app_env: str = "development"
    app_jwt_secret: str = Field(..., alias="APP_JWT_SECRET")
    token_encryption_key: str = Field(..., alias="TOKEN_ENCRYPTION_KEY")
    mongodb_uri: str = Field(..., alias="MONGODB_URI")
    nebius_api_key: str | None = Field(default=None, alias="NEBIUS_API_KEY")
    google_oauth_client_id: str = Field(..., alias="GOOGLE_OAUTH_CLIENT_ID")
    google_oauth_client_secret: str = Field(..., alias="GOOGLE_OAUTH_CLIENT_SECRET")
    google_oauth_redirect_uri: str = Field(..., alias="GOOGLE_OAUTH_REDIRECT_URI")

    model_config = SettingsConfigDict(
        env_file=str(ROOT_DIR / ".env"),
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )


@lru_cache
def get_settings() -> Settings:
    return Settings()
