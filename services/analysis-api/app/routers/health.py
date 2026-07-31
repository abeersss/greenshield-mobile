from __future__ import annotations

from fastapi import APIRouter

from app.core.config import settings

router = APIRouter(tags=["health"])


@router.get("/health")
def health() -> dict:
    """Liveness — process is up. Never checks dependencies (that's /ready)."""
    return {"status": "ok", "environment": settings.environment}


@router.get("/ready")
def ready() -> dict:
    """Readiness — dependencies this process actually needs are reachable.

    This MVP slice has no hard dependency on Postgres/Redis yet (URL/text
    analysis is stateless), so readiness currently mirrors liveness. Once
    /v1/reports persists to Postgres, this must actually ping it and return
    503 on failure — tracked as a follow-up, called out explicitly rather
    than silently reporting ready=true for an unchecked dependency.
    """
    return {
        "status": "ok",
        "checks": {
            "database": "not_yet_wired" if not settings.database_url else "configured_unchecked",
            "redis": "not_yet_wired" if not settings.redis_url else "configured_unchecked",
        },
    }
