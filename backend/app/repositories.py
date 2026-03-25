from datetime import UTC, datetime
from uuid import uuid4
from typing import Any
import re

from pymongo.collection import Collection

from .db import get_database
from .models import InboxItemCreateRequest, IntegrationConnectionCreate, MemoryItemCreateRequest


_fallback_oauth_states: dict[str, dict[str, Any]] = {}
_fallback_connections: dict[tuple[str, str, str], dict[str, Any]] = {}
_fallback_memory_items: list[dict[str, Any]] = []
_fallback_inbox_items: list[dict[str, Any]] = []


def _connections() -> Collection[dict[str, Any]]:
    return get_database()["integration_connections"]


def _oauth_states() -> Collection[dict[str, Any]]:
    return get_database()["oauth_states"]


def _memory_items() -> Collection[dict[str, Any]]:
    return get_database()["memory_items"]


def _inbox_items() -> Collection[dict[str, Any]]:
    return get_database()["inbox_items"]


def save_oauth_state(state: str, payload: dict[str, Any]) -> None:
    now = datetime.now(UTC)
    try:
        _oauth_states().update_one(
            {"state": state},
            {
                "$set": {
                    **payload,
                    "state": state,
                    "updated_at": now,
                },
                "$setOnInsert": {"created_at": now},
            },
            upsert=True,
        )
    except Exception:
        created_at = _fallback_oauth_states.get(state, {}).get("created_at", now)
        _fallback_oauth_states[state] = {
            **payload,
            "state": state,
            "created_at": created_at,
            "updated_at": now,
        }


def pop_oauth_state(state: str) -> dict[str, Any] | None:
    try:
        return _oauth_states().find_one_and_delete({"state": state})
    except Exception:
        return _fallback_oauth_states.pop(state, None)


def upsert_google_connection(connection: IntegrationConnectionCreate) -> None:
    key = (connection.user_id, connection.environment_id, connection.provider)
    try:
        _connections().update_one(
            {
                "user_id": connection.user_id,
                "environment_id": connection.environment_id,
                "provider": connection.provider,
            },
            {"$set": connection.model_dump()},
            upsert=True,
        )
    except Exception:
        _fallback_connections[key] = connection.model_dump()


def create_memory_item(payload: MemoryItemCreateRequest) -> dict[str, Any]:
    now = datetime.now(UTC)
    item = {
        "id": str(uuid4()),
        "user_id": payload.user_id,
        "environment_id": payload.environment_id,
        "source_type": payload.source_type,
        "title": payload.title,
        "body": payload.body,
        "subtitle": payload.subtitle,
        "prompt": payload.prompt,
        "metadata": payload.metadata,
        "created_at": now,
        "updated_at": now,
    }
    try:
        _memory_items().insert_one(item)
    except Exception:
        _fallback_memory_items.append(item)
    return item


def create_inbox_item(payload: InboxItemCreateRequest) -> dict[str, Any]:
    now = datetime.now(UTC)
    item = {
        "id": str(uuid4()),
        "user_id": payload.user_id,
        "environment_id": payload.environment_id,
        "kind": payload.kind,
        "title": payload.title,
        "summary": payload.summary,
        "source_type": payload.source_type,
        "metadata": payload.metadata,
        "created_at": now,
        "updated_at": now,
    }
    try:
        _inbox_items().insert_one(item)
    except Exception:
        _fallback_inbox_items.append(item)
    return item


def list_inbox_items(*, user_id: str, environment_id: str) -> list[dict[str, Any]]:
    try:
        cursor = _inbox_items().find(
            {
                "user_id": user_id,
                "environment_id": environment_id,
            }
        ).sort("updated_at", -1)
        return list(cursor)
    except Exception:
        return sorted(
            [
                item
                for item in _fallback_inbox_items
                if item["user_id"] == user_id and item["environment_id"] == environment_id
            ],
            key=lambda item: item.get("updated_at", datetime.min.replace(tzinfo=UTC)),
            reverse=True,
        )


def seed_demo_inbox(*, user_id: str, environment_id: str) -> list[dict[str, Any]]:
    existing = list_inbox_items(user_id=user_id, environment_id=environment_id)
    if existing:
        return existing

    demo_items = [
        InboxItemCreateRequest(
            user_id=user_id,
            environment_id=environment_id,
            kind="alert",
            title="Philips internship alert",
            summary="Gmail email matched your CS eligibility filter and includes a Friday deadline.",
            source_type="gmail",
            metadata={
                "company": "Philips",
                "deadline": "2026-03-27T17:00:00+05:30",
                "salary": "12 LPA",
                "link": "https://example.com/apply",
            },
        ),
        InboxItemCreateRequest(
            user_id=user_id,
            environment_id=environment_id,
            kind="approval",
            title="Create reminder for internship deadline",
            summary="Schedule a reminder today at 7:00 PM for the Philips application cutoff.",
            source_type="system",
            metadata={
                "proposed_action": "create_reminder",
                "target_deadline": "2026-03-27T17:00:00+05:30",
            },
        ),
    ]

    return [create_inbox_item(item) for item in demo_items]


def _normalize_text(value: str | None) -> str:
    return re.sub(r"\s+", " ", (value or "").strip()).lower()


def _tokenize(value: str) -> list[str]:
    return [token for token in re.findall(r"[a-z0-9]{2,}", value.lower()) if token]


def _build_snippet(text: str, query_tokens: list[str]) -> str:
    clean = re.sub(r"\s+", " ", text).strip()
    if not clean:
        return ""
    for token in query_tokens:
        index = clean.lower().find(token)
        if index >= 0:
            start = max(0, index - 60)
            end = min(len(clean), index + 140)
            return clean[start:end].strip()
    return clean[:180].strip()


def _score_memory_item(item: dict[str, Any], query: str) -> tuple[float, str]:
    normalized_query = _normalize_text(query)
    query_tokens = _tokenize(normalized_query)
    title = item.get("title") or ""
    subtitle = item.get("subtitle") or ""
    body = item.get("body") or ""
    prompt = item.get("prompt") or ""

    haystack = {
        "title": _normalize_text(title),
        "subtitle": _normalize_text(subtitle),
        "body": _normalize_text(body),
        "prompt": _normalize_text(prompt),
    }

    score = 0.0
    if normalized_query and normalized_query in haystack["title"]:
        score += 8
    if normalized_query and normalized_query in haystack["subtitle"]:
        score += 5
    if normalized_query and normalized_query in haystack["body"]:
        score += 4
    if normalized_query and normalized_query in haystack["prompt"]:
        score += 2

    for token in query_tokens:
        if token in haystack["title"]:
            score += 3
        if token in haystack["subtitle"]:
            score += 2
        if token in haystack["body"]:
            score += 1.5
        if token in haystack["prompt"]:
            score += 0.75

    metadata = item.get("metadata") or {}
    tags = " ".join(str(value) for value in metadata.values() if isinstance(value, (str, int, float)))
    tags_normalized = _normalize_text(tags)
    for token in query_tokens:
        if token in tags_normalized:
            score += 0.5

    snippet = _build_snippet(body or subtitle or title, query_tokens)
    return score, snippet


def search_memory_items(*, user_id: str, environment_id: str, query: str) -> list[dict[str, Any]]:
    try:
        cursor = _memory_items().find(
            {
                "user_id": user_id,
                "environment_id": environment_id,
            }
        ).sort("updated_at", -1)
        raw_items = [dict(item) for item in cursor]
    except Exception:
        raw_items = [
            dict(item)
            for item in _fallback_memory_items
            if item["user_id"] == user_id and item["environment_id"] == environment_id
        ]

    scored: list[dict[str, Any]] = []
    for item in raw_items:
        score, snippet = _score_memory_item(item, query)
        if score <= 0:
            continue
        item["score"] = round(score, 3)
        item["snippet"] = snippet
        scored.append(item)

    scored.sort(
        key=lambda item: (
            item.get("score", 0),
            item.get("updated_at", datetime.min.replace(tzinfo=UTC)),
        ),
        reverse=True,
    )
    return scored[:8]
