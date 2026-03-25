from fastapi.testclient import TestClient

from app.main import app
import app.main as main_module


client = TestClient(app)


def test_health() -> None:
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "itremembers-api"}


def test_chat_ask() -> None:
    main_module.search_memory_items = lambda **_: []
    main_module.synthesize_memory_answer = lambda **_: None

    response = client.post(
        "/chat/ask",
        json={
            "query": "What did I miss today?",
            "user_id": "demo-user",
            "environment_id": "personal-env",
        },
    )

    payload = response.json()

    assert response.status_code == 200
    assert "Gmail alert" in payload["answer"]
    assert payload["citations"]


def test_memory_create_and_search() -> None:
    memory_bucket = []

    def fake_create_memory_item(payload):
        item = {
            "id": "memory-1",
            "user_id": payload.user_id,
            "environment_id": payload.environment_id,
            "source_type": payload.source_type,
            "title": payload.title,
            "body": payload.body,
            "subtitle": payload.subtitle,
            "prompt": payload.prompt,
            "metadata": payload.metadata,
            "created_at": "2026-03-26T00:00:00Z",
            "updated_at": "2026-03-26T00:00:00Z",
        }
        memory_bucket.append(item)
        return item

    def fake_search_memory_items(*, user_id, environment_id, query):
        return [
            {
                **item,
                "score": 9.5,
                "snippet": item["body"][:120],
            }
            for item in memory_bucket
            if item["user_id"] == user_id
            and item["environment_id"] == environment_id
            and query.lower() in item["title"].lower()
        ]

    main_module.create_memory_item = fake_create_memory_item
    main_module.search_memory_items = fake_search_memory_items
    main_module.synthesize_memory_answer = lambda **_: "Memory-backed answer"

    created = client.post(
        "/memory/items",
        json={
            "user_id": "demo-user",
            "environment_id": "personal-env",
            "source_type": "smart_note",
            "title": "Scholarship deadline",
            "subtitle": "Recovered from notes",
            "body": "Submit the scholarship application before Friday evening.",
            "metadata": {"origin": "test"},
        },
    )

    assert created.status_code == 200
    payload = created.json()
    assert payload["title"] == "Scholarship deadline"

    search = client.get(
        "/memory/search",
        params={
            "user_id": "demo-user",
            "environment_id": "personal-env",
            "query": "scholarship",
        },
    )

    assert search.status_code == 200
    items = search.json()["items"]
    assert any(item["title"] == "Scholarship deadline" for item in items)
    assert items[0]["score"] == 9.5
    assert items[0]["snippet"]


def test_chat_ask_uses_memory_results() -> None:
    main_module.search_memory_items = lambda **_: [
        {
            "id": "memory-1",
            "user_id": "demo-user",
            "environment_id": "personal-env",
            "source_type": "smart_note",
            "title": "Scholarship deadline",
            "body": "Submit the scholarship application before Friday evening.",
            "subtitle": "Recovered from notes",
            "prompt": None,
            "metadata": {},
            "score": 11.0,
            "snippet": "Submit the scholarship application before Friday evening.",
            "created_at": "2026-03-26T00:00:00Z",
            "updated_at": "2026-03-26T00:00:00Z",
        }
    ]
    main_module.synthesize_memory_answer = lambda **_: "You still need to submit the scholarship application before Friday evening."

    response = client.post(
        "/chat/ask",
        json={
            "query": "What deadline am I missing?",
            "user_id": "demo-user",
            "environment_id": "personal-env",
        },
    )

    payload = response.json()

    assert response.status_code == 200
    assert "scholarship application" in payload["answer"].lower()
    assert "score" in payload["citations"][0].lower()


def test_inbox_seed_and_list() -> None:
    inbox_bucket = []

    def fake_create_inbox_item(payload):
        item = {
            "id": f"inbox-{len(inbox_bucket) + 1}",
            "user_id": payload.user_id,
            "environment_id": payload.environment_id,
            "kind": payload.kind,
            "title": payload.title,
            "summary": payload.summary,
            "source_type": payload.source_type,
            "metadata": payload.metadata,
            "created_at": "2026-03-26T00:00:00Z",
            "updated_at": "2026-03-26T00:00:00Z",
        }
        inbox_bucket.append(item)
        return item

    def fake_list_inbox_items(*, user_id, environment_id):
        return [
            item
            for item in inbox_bucket
            if item["user_id"] == user_id and item["environment_id"] == environment_id
        ]

    def fake_seed_demo_inbox(*, user_id, environment_id):
        if inbox_bucket:
            return fake_list_inbox_items(user_id=user_id, environment_id=environment_id)
        fake_create_inbox_item(
            type(
                "Payload",
                (),
                {
                    "user_id": user_id,
                    "environment_id": environment_id,
                    "kind": "alert",
                    "title": "Philips internship alert",
                    "summary": "Gmail email matched your CS eligibility filter and includes a Friday deadline.",
                    "source_type": "gmail",
                    "metadata": {"company": "Philips"},
                },
            )()
        )
        fake_create_inbox_item(
            type(
                "Payload",
                (),
                {
                    "user_id": user_id,
                    "environment_id": environment_id,
                    "kind": "approval",
                    "title": "Create reminder for internship deadline",
                    "summary": "Schedule a reminder today at 7:00 PM for the Philips application cutoff.",
                    "source_type": "system",
                    "metadata": {"proposed_action": "create_reminder"},
                },
            )()
        )
        return fake_list_inbox_items(user_id=user_id, environment_id=environment_id)

    main_module.create_inbox_item = fake_create_inbox_item
    main_module.list_inbox_items = fake_list_inbox_items
    main_module.seed_demo_inbox = fake_seed_demo_inbox

    seeded = client.post(
        "/inbox/demo-seed",
        params={"user_id": "demo-user", "environment_id": "personal-env"},
    )

    assert seeded.status_code == 200
    seeded_items = seeded.json()["items"]
    assert len(seeded_items) == 2
    assert seeded_items[0]["source_type"] in {"gmail", "system"}

    listed = client.get(
        "/inbox/items",
        params={"user_id": "demo-user", "environment_id": "personal-env"},
    )

    assert listed.status_code == 200
    assert len(listed.json()["items"]) == 2
