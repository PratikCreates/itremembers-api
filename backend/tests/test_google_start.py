from fastapi.testclient import TestClient

from app.main import app
import app.google_auth as google_auth_module


client = TestClient(app)


def test_google_auth_start_requires_context() -> None:
    response = client.get("/auth/google/start")

    assert response.status_code == 422


def test_google_auth_start_returns_google_url() -> None:
    google_auth_module.save_oauth_state = lambda state, payload: None

    response = client.get(
        "/auth/google/start",
        params={"user_id": "user-1", "environment_id": "env-1"},
    )

    payload = response.json()

    assert response.status_code == 200
    assert payload["state"]
    assert payload["authorization_url"].startswith("https://accounts.google.com/o/oauth2/v2/auth")
    assert "gmail.readonly" in payload["authorization_url"]
