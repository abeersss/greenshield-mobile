# Real Android MVP — Security Review

Scope: everything added on `feature/real-android-mvp` (Sprint 5 of the sprint
log) — `services/analysis-api`, `apps/mobile/lib/data/real_*_repository.dart`,
and `apps/mobile/android-overlay/`. This is a manual source-level review
plus real, executed checks (test coverage, direct function calls against
real inputs) — not an automated SAST/dependency-scan pass and not a
penetration test. It does not replace either; both are recommended before
this goes to real users (see Unresolved Issues).

## Method

Everything below marked **Verified** was actually run in this session
(pytest, direct Python calls against real DNS/IP inputs, `grep` across the
Kotlin sources). Everything marked **Reviewed (not executed)** is a
manual-read finding against Dart/Kotlin code that could not be compiled or
run in this sandbox (see `build-attempt-log-2026-07-31.txt` for why).

## Findings

### 1. No authentication on any analysis-api endpoint — Reviewed (not executed), real gap

`POST /v1/analyze/url`, `POST /v1/analyze/text`, `POST /v1/reports`,
`GET /v1/jobs/{id}`, and `DELETE /v1/user/data` (`app/routers/*.py`) have no
auth middleware, no API key check, and no JWT validation — confirmed by
reading `app/main.py` (only CORS + logging middleware registered) and every
router file. The mobile app's `RealProtectRepository` (`lib/data/
real_protect_repository.dart`) sends no `Authorization` header. This means
today, anyone who can reach the staging URL can call these endpoints
directly, bypassing the app entirely. The milestone brief explicitly called
for an "auth/rate-limited API." Rate limiting exists (see #2); auth does
not yet. **This should be closed before any real staging URL is
internet-reachable**, e.g. by requiring the same guest/account token the
existing `authentication` service already issues (Sprint 2), validated the
same way `api-gateway`'s `JwtAuthGuard` does.

### 2. Rate limiting is per-source-IP and in-memory only — Reviewed, documented gap (already known)

`app/core/rate_limit.py`'s `FixedWindowRateLimiter` keys on
`request.client.host`. Behind a reverse proxy/load balancer that doesn't
forward the real client IP, every request could appear to come from one IP
(one shared limit for all real users); behind carrier-grade NAT (common on
mobile networks), many distinct real users could share one IP (one user's
abuse locks out others sharing that NAT). It's also single-instance —
already documented in `services/analysis-api/README.md` as needing a
Redis-backed replacement for multi-replica staging, which is correct and
sufficient, but the per-IP keying issue is a second, separate limitation
not previously written down.

### 3. `DELETE /v1/user/data` trusts a self-reported header — Reviewed, real gap (currently low-impact, will matter later)

`app/routers/user_data.py` accepts any `X-User-Id` header with no proof the
caller controls that ID, hashes it, and calls `storage.delete_user_data()`.
Today this is genuinely harmless — `delete_user_data()` always returns 0
because no report is user-scoped yet (also documented honestly in the
code's own docstring). But this is a real gap that must be closed *before*,
not after, reports start being tagged with a real user ID: at that point,
an unauthenticated caller could delete any other user's data just by
supplying their ID. Flagging now so it isn't missed when that wiring lands.

### 4. SSRF-protection module had zero automated test coverage — Verified and fixed this session

`app/core/redirect_resolver.py` — the code that stops the URL analyzer from
being used to probe internal networks or reach a cloud-metadata endpoint —
had 0/85 statements covered by any test (confirmed via `pytest --cov`
before this session's changes, and via `grep -rn resolve_host_safety
tests/` returning no hits). A prior sprint-log entry claimed this was
"verified against real DNS resolution," but that check, if it happened,
was never captured as a persisted, re-runnable test — it could have
regressed silently on any future edit. **Fixed this session**: added
`tests/test_redirect_resolver.py` (11 new tests, all passing), which
exercises `_is_blocked_ip`/`resolve_host_safety` against real loopback,
RFC1918-private, link-local/cloud-metadata, multicast, and public
addresses using real DNS resolution (`socket.getaddrinfo`, no network
egress required — this is local resolver behavior). Coverage of this
module rose from 26% to 55%; the still-uncovered 45% is the actual
live-HTTP-redirect-following loop, which needs `ALLOW_OUTBOUND_REQUESTS=true`
and either live network or a mocked HTTP server to exercise — not done
this session, listed under Unresolved Issues.

A secondary, real finding from writing these tests: `169.254.169.254` (the
AWS/GCP/Azure/DigitalOcean instance-metadata address — the classic
SSRF-to-credential-theft target) is correctly blocked, but via the
`is_private` branch, not the dedicated `_METADATA_IPS` check the code's own
comment describes — Python's `ipaddress.IPv4Address.is_private` already
returns `True` for the whole `169.254.0.0/16` link-local block, so the
metadata-specific branch is unreachable dead code for that address. The
safety property holds (the address is blocked either way); the label/dead
code is a minor accuracy issue, not a vulnerability, and is now documented
in the new test rather than silently left inconsistent.

### 5. CORS defaults to `*` with no staging guard — Reviewed, real gap

`app/core/config.py`'s `cors_allowed_origins` defaults to `["*"]`, correctly
labeled in `.env.example` as "local dev only, MUST restrict in staging/
production" — but nothing in code enforces that. Unlike the mobile app's
`AppConfig.assertAnalysisApiConfigured()` (which throws at startup if a
non-demo flavor's backend URL is empty/localhost), there is no equivalent
`assert_cors_configured()` on the backend that fails startup if
`APP_ENV=staging|production` and `CORS_ALLOWED_ORIGINS` is still unset/`*`.
Cheap to add; recommended before first staging deploy.

### 6. No PII in Kotlin native logs — Verified, real pass

`grep -n "Log\.\|println\|print(" apps/mobile/android-overlay/**/*.kt`
(838 lines across 4 files) returned zero matches — `ContactsScanner.kt`,
`PhotoDuplicateScanner.kt`, `UsageStatsAdviser.kt`, and `MainActivity.kt`
contain no logging calls at all, so there is no logging path that could
leak contact names, phone numbers, or photo file paths. This directly
satisfies the milestone brief's explicit "do not use real contact values
in logs or analytics" requirement, for the logging surface that exists
today. (Caveat: since this Kotlin has never been compiled or run — see the
build-attempt log — this confirms the *source* contains no logging calls,
not that a compiled binary behaves this way; a determined reviewer should
re-grep after the first real compile in case a merge/edit reintroduces
one.)

### 7. SQL is fully parameterized — Verified, real pass

`app/core/storage.py`'s four write/read functions all use `?`-placeholder
parameterized queries via the stdlib `sqlite3` module — no string
interpolation into SQL anywhere in this file. No SQL-injection surface
found.

### 8. SQLite database path is a predictable `/tmp` file — Reviewed, low-severity gap

`storage.py` defaults to `/tmp/greenshield_analysis_api.db` when
`DATABASE_URL` is unset. On a shared host this is a predictable,
world-readable-by-default location; low severity today since the DB holds
only anonymous report/job rows, but worth tightening (restrictive file
permissions, or simply always requiring `DATABASE_URL` outside local dev)
before it holds anything more sensitive.

### 9. Backend response latency (informational, not a security finding)

Measured in-process (FastAPI `TestClient`, single process, no real network
hop — see Performance Metrics below) as a sanity check, not a load test.

## Unresolved from this review

- No authenticated endpoint anywhere in `analysis-api` (finding #1) — the
  single highest-priority item.
- No automated SAST (Semgrep/CodeQL) or dependency vulnerability scan has
  been run against the new Python or Kotlin code this session — the
  existing CI pipeline doesn't yet include one (tracked from Sprint 1,
  still open).
- Redirect-following (live-HTTP) code path in `redirect_resolver.py` is
  still untested (finding #4's remaining 45%).
- No review has been done of the `mobile_scanner`/`http` third-party
  package supply chain (their own dependency trees, CVE history) — this
  sandbox cannot reach pub.dev to even inspect their `pubspec.yaml`s (see
  build-attempt log).
- No secrets-in-code scan was manually re-run this session beyond CI's
  existing `gitleaks` job, which has not run against this branch yet
  (branch not pushed).
