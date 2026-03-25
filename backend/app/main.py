from fastapi import FastAPI

from .db import ping_database
from .google_auth import router as google_auth_router
from .llm import synthesize_memory_answer
from .models import (
    AskRequest,
    AskResponse,
    DbHealthResponse,
    HealthResponse,
    InboxItemCreateRequest,
    InboxItemResponse,
    InboxListResponse,
    MemoryItemCreateRequest,
    MemoryItemResponse,
    MemorySearchResponse,
)
from .repositories import (
    create_inbox_item,
    create_memory_item,
    list_inbox_items,
    search_memory_items,
    seed_demo_inbox,
)


app = FastAPI(title="ItRemembers API", version="0.1.0")
app.include_router(google_auth_router)


@app.get("/health", response_model=HealthResponse)
def health() -> HealthResponse:
    return HealthResponse(status="ok", service="itremembers-api")


@app.get("/health/db", response_model=DbHealthResponse)
def health_db() -> DbHealthResponse:
    ping_database()
    return DbHealthResponse(status="ok", service="itremembers-api", database="itremembers")


@app.post("/chat/ask", response_model=AskResponse)
def chat_ask(payload: AskRequest) -> AskResponse:
    query = payload.query.lower()
    matched_items = search_memory_items(
        user_id=payload.user_id,
        environment_id=payload.environment_id,
        query=payload.query,
    )

    if matched_items:
        top = matched_items[:3]
        citations = [
            f"{item['source_type']}: {item['title']} (score {item.get('score', 0):.1f})"
            for item in top
        ]
        answer = synthesize_memory_answer(query=payload.query, memory_items=top)
        if not answer:
            answer = "Here is the most relevant memory context I found: " + " ".join(
                item.get("snippet") or item["body"] for item in top
            )
        return AskResponse(
            answer=answer,
            citations=citations,
            suggested_actions=["Open matching note", "Create reminder from result", "Ask follow-up"],
        )

    if "miss" in query or "today" in query:
        return AskResponse(
            answer=(
                "You have 1 Gmail alert in Inbox, 2 action items scheduled for today, "
                "and a pending Google connection setup step."
            ),
            citations=[
                "Inbox: Philips internship email matched your criteria.",
                "Today: Submit resume at 7:00 PM.",
                "Smart Note: Finish the Google OAuth callback next.",
            ],
            suggested_actions=[
                "Open Inbox",
                "Create reminder review block",
            ],
        )

    if "reminder" in query or "task" in query:
        return AskResponse(
            answer="I can turn your pending deadline into a reminder and keep it in Today after confirmation.",
            citations=[
                "Inbox: Approval needed for Friday 5 PM deadline.",
            ],
            suggested_actions=[
                "Create Friday reminder",
            ],
        )

    return AskResponse(
        answer=(
            "I found relevant memory context, but this MVP answer path is still bounded. "
            "Try asking about missed items, reminders, or inbox actions."
        ),
        citations=[
            "Smart Journal: Weekly reflection.",
            "Context hint: recovered from notes.",
        ],
        suggested_actions=[
            "Ask what you missed today",
            "Ask to create a reminder",
        ],
    )


@app.get("/inbox/items", response_model=InboxListResponse)
def get_inbox_items(user_id: str, environment_id: str) -> InboxListResponse:
    items = list_inbox_items(user_id=user_id, environment_id=environment_id)
    return InboxListResponse(items=[InboxItemResponse(**item) for item in items])


@app.post("/inbox/items", response_model=InboxItemResponse)
def post_inbox_item(payload: InboxItemCreateRequest) -> InboxItemResponse:
    item = create_inbox_item(payload)
    return InboxItemResponse(**item)


@app.post("/inbox/demo-seed", response_model=InboxListResponse)
def post_inbox_demo_seed(user_id: str, environment_id: str) -> InboxListResponse:
    items = seed_demo_inbox(user_id=user_id, environment_id=environment_id)
    return InboxListResponse(items=[InboxItemResponse(**item) for item in items])


@app.post("/memory/items", response_model=MemoryItemResponse)
def post_memory_item(payload: MemoryItemCreateRequest) -> MemoryItemResponse:
    item = create_memory_item(payload)
    return MemoryItemResponse(**item)


@app.get("/memory/search", response_model=MemorySearchResponse)
def get_memory_search(user_id: str, environment_id: str, query: str) -> MemorySearchResponse:
    items = search_memory_items(
        user_id=user_id,
        environment_id=environment_id,
        query=query,
    )
    return MemorySearchResponse(items=[MemoryItemResponse(**item) for item in items])
