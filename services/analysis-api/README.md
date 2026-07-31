# analysis-api

Real, rule-based URL and Arabic/English scam-text analysis service for the
GreenShield **staging** flavor. No hard-coded verdicts, no mock responses —
every result is derived from actual heuristic evidence (see
`app/core/url_analysis.py` and `app/core/text_analysis.py`).

This is a genuinely separate stack decision from the existing NestJS
`api-gateway`/`authentication` services (Phase 0 chose NestJS for those).
Python/FastAPI was chosen specifically for this analysis engine per the
product owner's explicit instruction for the real-Android-MVP milestone —
see `docs/product/sprint-log.md` for the recorded decision. The mobile app
talks to this service directly (staging URL, `ANALYSIS_API_BASE_URL`), not
through the NestJS gateway, for this MVP slice.

## Run locally

```bash
cd services/analysis-api
pip install -r requirements-dev.txt
PYTHONPATH=. uvicorn app.main:app --reload --port 8000
```

Then:

```bash
curl http://127.0.0.1:8000/health
curl -X POST http://127.0.0.1:8000/v1/analyze/url \
  -H "Content-Type: application/json" \
  -d '{"url": "https://bit.ly/example"}'
```

Interactive API docs: `http://127.0.0.1:8000/docs` (FastAPI auto-generated
from the same Pydantic models validated by the test suite).

## Test

```bash
PYTHONPATH=. pytest -v
```

43 tests, all real (no mocked analysis logic) — `tests/test_url_analysis.py`
and `tests/test_text_analysis.py` exercise the heuristic engines directly;
`tests/test_api.py` exercises the full ASGI app via `TestClient`;
`tests/test_redirect_resolver.py` exercises the SSRF-safety layer directly
against real DNS resolution and real IP classification (added after a
security review found this module — the one that stops the URL analyzer
being used to probe internal networks — had zero test coverage; see
`docs/security/real-android-mvp-security-review.md`). 88% statement
coverage overall (`pytest --cov=app --cov-report=term-missing`); full
breakdown in `docs/product/real-android-mvp-test-results-and-coverage.md`.

## What is real vs. a documented limitation right now

| Area | Status |
|---|---|
| URL heuristic scoring (punycode, homograph, IP-literal, shortener, brand mismatch, credential keywords, port, subdomain count) | Real |
| Arabic/English scam-text pattern detection (13 categories) | Real |
| SSRF-safe redirect resolution (blocks loopback/private/link-local/metadata) | Real logic, verified against real DNS resolution in this sandbox; **outbound HTTP calls are disabled by default** (`ALLOW_OUTBOUND_REQUESTS=false`) so tests never depend on live network — staging MUST set this `true` |
| Threat-intelligence / domain-age provider lookups | Not implemented — no licensed provider is configured; every response honestly reports this in `provider_results[]`/`limitations[]` instead of guessing |
| Rate limiting | Real, in-memory, single-instance only — Redis-backed limiting for multi-replica staging is a documented follow-up |
| `/v1/reports`, `/v1/jobs/{id}` persistence | Real SQLite writes (not mocked), not yet wired to Postgres |
| `DELETE /v1/user/data` | Real endpoint; honestly deletes 0 rows because no report is user-scoped yet in this MVP slice |
| Docker build | Dockerfile written; **not build-verified in the authoring sandbox** (no Docker daemon available there) — CI builds and verifies it for real |

## Environment variables

See `.env.example`.
