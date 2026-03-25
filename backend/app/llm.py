from __future__ import annotations

from functools import lru_cache

from openai import OpenAI

from .config import get_settings


MODEL_NAME = "meta-llama/Meta-Llama-3.1-8B-Instruct-fast"


@lru_cache
def get_nebius_client() -> OpenAI | None:
    settings = get_settings()
    if not settings.nebius_api_key:
        return None
    return OpenAI(
        base_url="https://api.tokenfactory.nebius.com/v1/",
        api_key=settings.nebius_api_key,
    )


def synthesize_memory_answer(*, query: str, memory_items: list[dict]) -> str | None:
    client = get_nebius_client()
    if client is None or not memory_items:
        return None

    context_lines = []
    for index, item in enumerate(memory_items[:4], start=1):
        context_lines.append(
            "\n".join(
                [
                    f"[Memory {index}]",
                    f"source_type: {item.get('source_type', 'unknown')}",
                    f"title: {item.get('title', '')}",
                    f"subtitle: {item.get('subtitle', '')}",
                    f"snippet: {item.get('snippet') or item.get('body', '')}",
                ]
            )
        )

    response = client.chat.completions.create(
        model=MODEL_NAME,
        temperature=0.2,
        max_tokens=220,
        messages=[
            {
                "role": "system",
                "content": (
                    "You are the memory runtime for ItRemembers. "
                    "Answer only from the supplied memory context. "
                    "Be concise and practical. "
                    "If the context is weak, say that clearly instead of inventing details."
                ),
            },
            {
                "role": "user",
                "content": "User question:\n"
                + query
                + "\n\nRetrieved memory context:\n\n"
                + "\n\n".join(context_lines),
            },
        ],
    )
    return response.choices[0].message.content
