from datetime import UTC, datetime
from typing import Any, Literal

from pydantic import BaseModel, Field


class HealthResponse(BaseModel):
    status: Literal["ok"]
    service: str


class DbHealthResponse(BaseModel):
    status: Literal["ok"]
    service: str
    database: str


class GoogleStartResponse(BaseModel):
    authorization_url: str
    state: str


class IntegrationConnectionCreate(BaseModel):
    user_id: str
    environment_id: str
    provider: Literal["google"]
    scopes: list[str]
    encrypted_tokens: str
    external_account_email: str | None = None
    external_account_subject: str | None = None
    created_at: datetime = Field(default_factory=lambda: datetime.now(UTC))
    updated_at: datetime = Field(default_factory=lambda: datetime.now(UTC))
    metadata: dict[str, Any] = Field(default_factory=dict)


class GoogleCallbackResponse(BaseModel):
    status: Literal["connected"]
    provider: Literal["google"]
    email: str | None = None
    environment_id: str


class AskRequest(BaseModel):
    query: str = Field(min_length=1)
    user_id: str = Field(min_length=1)
    environment_id: str = Field(min_length=1)


class AskResponse(BaseModel):
    answer: str
    citations: list[str] = Field(default_factory=list)
    suggested_actions: list[str] = Field(default_factory=list)


class InboxItemCreateRequest(BaseModel):
    user_id: str = Field(min_length=1)
    environment_id: str = Field(min_length=1)
    kind: Literal["alert", "suggested_action", "approval"]
    title: str = Field(min_length=1)
    summary: str = Field(min_length=1)
    source_type: Literal["gmail", "telegram", "system", "memory"] = "system"
    metadata: dict[str, Any] = Field(default_factory=dict)


class InboxItemResponse(BaseModel):
    id: str
    user_id: str
    environment_id: str
    kind: str
    title: str
    summary: str
    source_type: str
    metadata: dict[str, Any] = Field(default_factory=dict)
    created_at: datetime
    updated_at: datetime


class InboxListResponse(BaseModel):
    items: list[InboxItemResponse] = Field(default_factory=list)


class MemoryItemCreateRequest(BaseModel):
    user_id: str = Field(min_length=1)
    environment_id: str = Field(min_length=1)
    source_type: Literal["smart_note", "journal", "gmail", "chat_outcome", "accepted_action"]
    title: str = Field(min_length=1)
    body: str = Field(min_length=1)
    subtitle: str | None = None
    prompt: str | None = None
    metadata: dict[str, Any] = Field(default_factory=dict)


class MemoryItemResponse(BaseModel):
    id: str
    user_id: str
    environment_id: str
    source_type: str
    title: str
    body: str
    subtitle: str | None = None
    prompt: str | None = None
    metadata: dict[str, Any] = Field(default_factory=dict)
    score: float | None = None
    snippet: str | None = None
    created_at: datetime
    updated_at: datetime


class MemorySearchResponse(BaseModel):
    items: list[MemoryItemResponse] = Field(default_factory=list)
