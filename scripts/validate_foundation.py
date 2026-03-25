from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import urllib.error
import urllib.request
from dataclasses import dataclass
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
ENV_PATH = ROOT / ".env"


@dataclass
class CheckResult:
    name: str
    status: str
    detail: str


def load_dotenv(path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    if not path.exists():
        return values

    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        values[key.strip()] = value.strip().strip('"').strip("'")
    return values


ENV = load_dotenv(ENV_PATH)


def get_env(name: str) -> str:
    return os.environ.get(name) or ENV.get(name, "")


def ok(name: str, detail: str) -> CheckResult:
    return CheckResult(name=name, status="OK", detail=detail)


def warn(name: str, detail: str) -> CheckResult:
    return CheckResult(name=name, status="WARN", detail=detail)


def fail(name: str, detail: str) -> CheckResult:
    return CheckResult(name=name, status="FAIL", detail=detail)


def check_required_env() -> CheckResult:
    required = [
        "GOOGLE_OAUTH_CLIENT_ID",
        "GOOGLE_OAUTH_CLIENT_SECRET",
        "GOOGLE_OAUTH_REDIRECT_URI",
        "APP_JWT_SECRET",
        "TOKEN_ENCRYPTION_KEY",
        "MONGODB_URI",
        "NEBIUS_API_KEY",
        "GEMINI_FREE_TIER_API_KEY",
        "GEMINI_PAID_API_KEY",
        "GEMINI_ACTIVE_TIER",
        "TELEGRAM_BOT_TOKEN",
        "FIREBASE_PROJECT_ID",
    ]
    missing = [name for name in required if not get_env(name)]
    if missing:
        return fail("Required env", f"Missing: {', '.join(missing)}")
    return ok("Required env", "All required environment variables are present.")


def check_flutter() -> CheckResult:
    flutter = shutil.which("flutter")
    if not flutter:
        fallback = Path(r"C:\tools\flutter\bin\flutter.bat")
        flutter = str(fallback) if fallback.exists() else ""
    if not flutter:
        return fail("Flutter", "Flutter CLI is not available on PATH or at C:\\tools\\flutter\\bin\\flutter.bat.")

    try:
        completed = subprocess.run(
            [flutter, "--version"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=90,
            check=False,
        )
    except Exception as exc:  # pragma: no cover - setup diagnostics
        return fail("Flutter", f"Unable to execute Flutter CLI: {exc}")

    if completed.returncode != 0:
        return fail("Flutter", completed.stderr.strip() or "Flutter returned a non-zero exit code.")

    first_line = completed.stdout.splitlines()[0] if completed.stdout else "Flutter CLI available."
    return ok("Flutter", first_line)


def check_files() -> list[CheckResult]:
    results = []
    files = [
        ROOT / "app" / "lib" / "firebase_options.dart",
        ROOT / "app" / "android" / "app" / "google-services.json",
        ROOT / ".env.example",
        ROOT / "docs" / "MASTER_PLAN.md",
        ROOT / "context.md",
    ]
    for path in files:
        if path.exists():
            results.append(ok("File", f"{path.relative_to(ROOT)} exists."))
        else:
            results.append(fail("File", f"{path.relative_to(ROOT)} is missing."))
    return results


def http_json(url: str, headers: dict[str, str] | None = None, timeout: int = 20) -> dict:
    request = urllib.request.Request(url, headers=headers or {})
    with urllib.request.urlopen(request, timeout=timeout) as response:
        payload = response.read().decode("utf-8")
        return json.loads(payload)


def check_telegram() -> CheckResult:
    token = get_env("TELEGRAM_BOT_TOKEN")
    if not token:
        return fail("Telegram", "TELEGRAM_BOT_TOKEN is missing.")

    try:
        payload = http_json(f"https://api.telegram.org/bot{token}/getMe")
    except urllib.error.URLError as exc:
        return fail("Telegram", f"Telegram API check failed: {exc}")

    if payload.get("ok"):
        username = payload.get("result", {}).get("username", "unknown")
        return ok("Telegram", f"Bot token is valid for @{username}.")
    return fail("Telegram", "Telegram API returned a non-ok response.")


def check_gemini(name: str, env_name: str) -> CheckResult:
    api_key = get_env(env_name)
    if not api_key:
        return fail(name, f"{env_name} is missing.")

    try:
        payload = http_json(f"https://generativelanguage.googleapis.com/v1beta/models?key={api_key}")
    except urllib.error.URLError as exc:
        return fail(name, f"Gemini API check failed: {exc}")

    models = payload.get("models", [])
    if models:
        return ok(name, f"Gemini key is valid; models endpoint returned {len(models)} models.")
    return fail(name, "Gemini models endpoint returned no models.")


def check_nebius() -> CheckResult:
    api_key = get_env("NEBIUS_API_KEY")
    if not api_key:
        return fail("Nebius", "NEBIUS_API_KEY is missing.")

    try:
        payload = http_json(
            "https://api.studio.nebius.com/v1/models",
            headers={"Authorization": f"Bearer {api_key}"},
        )
    except urllib.error.URLError as exc:
        return fail("Nebius", f"Nebius API check failed: {exc}")

    data = payload.get("data", [])
    if payload.get("object") == "list" and data:
        return ok("Nebius", f"Nebius key is valid; models endpoint returned {len(data)} models.")
    return fail("Nebius", "Nebius models endpoint response was not valid.")


def check_google_alignment() -> CheckResult:
    client_id = get_env("GOOGLE_OAUTH_CLIENT_ID")
    firebase_project_id = get_env("FIREBASE_PROJECT_ID")
    google_services_path = ROOT / "app" / "android" / "app" / "google-services.json"

    if not client_id or not firebase_project_id or not google_services_path.exists():
        return fail("Google/Firebase alignment", "Missing OAuth env vars or google-services.json.")

    try:
        google_services = json.loads(google_services_path.read_text(encoding="utf-8"))
    except Exception as exc:  # pragma: no cover - setup diagnostics
        return fail("Google/Firebase alignment", f"Unable to read google-services.json: {exc}")

    project_info = google_services.get("project_info", {})
    package_name = (
        google_services.get("client", [{}])[0]
        .get("client_info", {})
        .get("android_client_info", {})
        .get("package_name", "")
    )
    project_number = project_info.get("project_number", "")
    project_id = project_info.get("project_id", "")

    if firebase_project_id != project_id:
        return fail(
            "Google/Firebase alignment",
            f"FIREBASE_PROJECT_ID is {firebase_project_id}, but google-services.json uses {project_id}.",
        )

    if project_number and project_number not in client_id:
        return fail(
            "Google/Firebase alignment",
            "OAuth client id project number does not match the Firebase Android configuration.",
        )

    return ok(
        "Google/Firebase alignment",
        f"Project {project_id} and package {package_name} are aligned with OAuth/Firebase config.",
    )


def check_mongo() -> CheckResult:
    uri = get_env("MONGODB_URI")
    if not uri:
        return fail("MongoDB", "MONGODB_URI is missing.")

    try:
        from pymongo.mongo_client import MongoClient
        from pymongo.server_api import ServerApi
    except Exception as exc:  # pragma: no cover - setup diagnostics
        return fail("MongoDB", f"pymongo is not available: {exc}")

    try:
        client = MongoClient(uri, server_api=ServerApi("1"), serverSelectionTimeoutMS=10000)
        client.admin.command("ping")
    except Exception as exc:  # pragma: no cover - setup diagnostics
        return fail("MongoDB", f"Ping failed: {exc}")

    return ok("MongoDB", "MongoDB ping succeeded.")


def main() -> int:
    results: list[CheckResult] = []
    results.append(check_required_env())
    results.append(check_flutter())
    results.extend(check_files())
    results.append(check_telegram())
    results.append(check_gemini("Gemini free", "GEMINI_FREE_TIER_API_KEY"))
    results.append(check_gemini("Gemini paid", "GEMINI_PAID_API_KEY"))
    results.append(check_nebius())
    results.append(check_google_alignment())
    results.append(check_mongo())

    print("ItRemembers foundation check\n")
    for result in results:
        print(f"[{result.status}] {result.name}: {result.detail}")

    fail_count = sum(1 for result in results if result.status == "FAIL")
    warn_count = sum(1 for result in results if result.status == "WARN")
    print(f"\nSummary: {fail_count} fail, {warn_count} warn, {len(results)} total checks.")

    return 1 if fail_count else 0


if __name__ == "__main__":
    sys.exit(main())
