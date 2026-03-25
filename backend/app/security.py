import base64
import hashlib
import json
import secrets
from typing import Any

from cryptography.fernet import Fernet


def _normalize_fernet_key(raw_key: str) -> bytes:
    try:
        candidate = raw_key.encode("utf-8")
        Fernet(candidate)
        return candidate
    except Exception:
        digest = hashlib.sha256(raw_key.encode("utf-8")).digest()
        return base64.urlsafe_b64encode(digest)


class TokenCipher:
    def __init__(self, raw_key: str) -> None:
        self._fernet = Fernet(_normalize_fernet_key(raw_key))

    def encrypt_json(self, payload: dict[str, Any]) -> str:
        return self._fernet.encrypt(json.dumps(payload).encode("utf-8")).decode("utf-8")

    def decrypt_json(self, payload: str) -> dict[str, Any]:
        return json.loads(self._fernet.decrypt(payload.encode("utf-8")).decode("utf-8"))


def generate_state_token() -> str:
    return secrets.token_urlsafe(32)
