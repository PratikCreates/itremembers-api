from app.models import InboxItemCreateRequest, MemoryItemCreateRequest
import app.repositories as repositories


def test_memory_and_inbox_fallback_when_database_unavailable(monkeypatch) -> None:
    repositories._fallback_memory_items.clear()
    repositories._fallback_inbox_items.clear()
    monkeypatch.setattr(
        repositories,
        "_memory_items",
        lambda: (_ for _ in ()).throw(RuntimeError("db down")),
    )
    monkeypatch.setattr(
        repositories,
        "_inbox_items",
        lambda: (_ for _ in ()).throw(RuntimeError("db down")),
    )

    memory_item = repositories.create_memory_item(
        MemoryItemCreateRequest(
            user_id="demo-user",
            environment_id="personal-env",
            source_type="smart_note",
            title="Exam prep",
            body="Finish operating systems revision tonight.",
        )
    )
    inbox_item = repositories.create_inbox_item(
        InboxItemCreateRequest(
            user_id="demo-user",
            environment_id="personal-env",
            kind="alert",
            title="Deadline alert",
            summary="Application closes tonight.",
            source_type="gmail",
        )
    )

    memory_results = repositories.search_memory_items(
        user_id="demo-user",
        environment_id="personal-env",
        query="operating systems",
    )
    inbox_results = repositories.list_inbox_items(
        user_id="demo-user",
        environment_id="personal-env",
    )

    assert memory_item["title"] == "Exam prep"
    assert memory_results
    assert memory_results[0]["score"] > 0
    assert inbox_item["title"] == "Deadline alert"
    assert len(inbox_results) == 1
