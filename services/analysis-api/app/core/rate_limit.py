"""In-memory fixed-window rate limiter.

This is the local-dev / single-instance fallback. A real multi-instance
staging/production deployment MUST back this with Redis (REDIS_URL is
already read in config.py) so limits are enforced across replicas — tracked
as a follow-up, not implemented here since it needs a live Redis to verify
against and this sandbox's automated tests must not depend on one.
"""
from __future__ import annotations

import time
from collections import defaultdict

from app.core.config import settings


class FixedWindowRateLimiter:
    def __init__(self, max_requests: int, window_seconds: int):
        self.max_requests = max_requests
        self.window_seconds = window_seconds
        self._hits: dict[str, list[float]] = defaultdict(list)

    def allow(self, key: str) -> bool:
        now = time.monotonic()
        window_start = now - self.window_seconds
        recent = [t for t in self._hits[key] if t >= window_start]
        recent.append(now)
        self._hits[key] = recent
        return len(recent) <= self.max_requests


rate_limiter = FixedWindowRateLimiter(
    max_requests=settings.rate_limit_requests,
    window_seconds=settings.rate_limit_window_seconds,
)
