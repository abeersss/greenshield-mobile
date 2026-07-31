"""Environment-based configuration for the analysis-api service.

Every value has a safe local-dev default, but staging/production deployments
MUST override the ones marked "must override in staging/production" via real
environment variables injected by the secret manager / container platform —
never by editing this file. See ../../.env.example for the full template.
"""
from __future__ import annotations

import os
from dataclasses import dataclass, field


def _bool_env(name: str, default: bool) -> bool:
    val = os.environ.get(name)
    if val is None:
        return default
    return val.strip().lower() in {"1", "true", "yes", "on"}


def _int_env(name: str, default: int) -> int:
    val = os.environ.get(name)
    if val is None or not val.strip():
        return default
    try:
        return int(val)
    except ValueError:
        return default


def _list_env(name: str, default: list[str]) -> list[str]:
    val = os.environ.get(name)
    if val is None or not val.strip():
        return default
    return [item.strip() for item in val.split(",") if item.strip()]


@dataclass(frozen=True)
class Settings:
    # "development" | "staging" | "production" — must override in staging/production
    environment: str = field(default_factory=lambda: os.environ.get("APP_ENV", "development"))

    # Comma-separated origins allowed to call this API. Must override in staging/production
    # (default is intentionally permissive for local dev only).
    cors_allowed_origins: list[str] = field(
        default_factory=lambda: _list_env("CORS_ALLOWED_ORIGINS", ["*"])
    )

    # Requests per IP per window for the anonymous/guest quota. Real users get a higher
    # quota once request-level auth is wired in (tracked separately from this MVP slice).
    rate_limit_requests: int = field(default_factory=lambda: _int_env("RATE_LIMIT_REQUESTS", 30))
    rate_limit_window_seconds: int = field(
        default_factory=lambda: _int_env("RATE_LIMIT_WINDOW_SECONDS", 60)
    )

    # Redirect-resolution safety limits (see core/redirect_resolver.py).
    max_redirects: int = field(default_factory=lambda: _int_env("MAX_REDIRECTS", 5))
    connect_timeout_seconds: float = field(
        default_factory=lambda: float(os.environ.get("CONNECT_TIMEOUT_SECONDS", "3.0"))
    )
    total_timeout_seconds: float = field(
        default_factory=lambda: float(os.environ.get("TOTAL_TIMEOUT_SECONDS", "8.0"))
    )
    max_response_bytes: int = field(
        default_factory=lambda: _int_env("MAX_RESPONSE_BYTES", 65_536)
    )

    # Whether redirect resolution actually makes outbound network calls. False in this
    # sandbox/CI by default so automated tests never depend on live network access;
    # staging/production MUST set this true via environment variable.
    allow_outbound_requests: bool = field(
        default_factory=lambda: _bool_env("ALLOW_OUTBOUND_REQUESTS", False)
    )

    # Database / cache — must override in staging/production. Local default points at
    # nothing real; the service degrades to in-memory rate limiting and no persistence
    # when these are unset, which is fine for unit tests but NOT for a real deployment.
    database_url: str | None = field(default_factory=lambda: os.environ.get("DATABASE_URL"))
    redis_url: str | None = field(default_factory=lambda: os.environ.get("REDIS_URL"))

    # Threat-intelligence / domain-age provider abstraction — unset means "no licensed
    # provider configured yet", which the engine must treat as a genuine limitation
    # (limitations[] in the response), never as "safe by default".
    threat_intel_provider: str | None = field(
        default_factory=lambda: os.environ.get("THREAT_INTEL_PROVIDER")
    )
    domain_age_provider: str | None = field(
        default_factory=lambda: os.environ.get("DOMAIN_AGE_PROVIDER")
    )


settings = Settings()
