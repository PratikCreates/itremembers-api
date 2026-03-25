from typing import Any

from pymongo import MongoClient
from pymongo.database import Database

from .config import get_settings


_client: MongoClient[dict[str, Any]] | None = None


def get_client() -> MongoClient[dict[str, Any]]:
    global _client
    if _client is None:
        settings = get_settings()
        _client = MongoClient(settings.mongodb_uri, serverSelectionTimeoutMS=10000)
    return _client


def get_database() -> Database[dict[str, Any]]:
    return get_client().get_database("itremembers")


def ping_database() -> dict[str, Any]:
    return get_client().admin.command("ping")
