# Real Android MVP — Test Results & Code Coverage

## Scope of what could be run

Only `services/analysis-api` (Python/FastAPI) can actually execute in this
sandbox. Every Dart/Flutter test (`apps/mobile/test/*.dart`, including the
new `flavor_test.dart`) and every Kotlin test that doesn't yet exist have
**not been run** — the `flutter` tool itself cannot bootstrap here (see
`build-attempt-log-2026-07-31.txt`). Reporting only what was actually
executed, not what should pass in theory.

## Backend: 43/43 passing

```
$ PYTHONPATH=. python3 -m pytest tests/ --cov=app --cov-report=term-missing -q
...........................................                              [100%]
================================ tests coverage ================================
Name                            Stmts   Miss  Cover   Missing
-------------------------------------------------------------
app/__init__.py                     0      0   100%
app/core/__init__.py                0      0   100%
app/core/config.py                 37      6    84%   18, 25-28, 35
app/core/rate_limit.py             17      0   100%
app/core/redirect_resolver.py      85     38    55%   37, 41, 43, 45, 62-63, 93-131
app/core/schemas.py                93      0   100%
app/core/storage.py                28      3    89%   67-72
app/core/text_analysis.py          47      2    96%   145, 149
app/core/url_analysis.py          144     15    90%   59-60, 64, 66, 68, 80, 101, 111, 137, 143-144, 192, 260, 270-271
app/main.py                        32      3    91%   55-57
app/routers/__init__.py             0      0   100%
app/routers/analyze.py             24      1    96%   18
app/routers/health.py              10      0   100%
app/routers/jobs.py                11      1    91%   22
app/routers/reports.py             13      0   100%
app/routers/user_data.py           12      0   100%
-------------------------------------------------------------
TOTAL                             553     69    88%
43 passed in 1.19s
```

32 tests carried over from earlier this milestone (`test_url_analysis.py`,
`test_text_analysis.py`, `test_api.py`) plus 11 new this session
(`test_redirect_resolver.py`, added after a security review found the
SSRF-protection module had zero coverage — see
`docs/security/real-android-mvp-security-review.md`, finding #4).

**Lowest-covered file: `redirect_resolver.py` at 55%.** The uncovered lines
(93–131) are the live-HTTP redirect-following loop, which only runs when
`ALLOW_OUTBOUND_REQUESTS=true` and needs either real network access or a
mocked HTTP server to exercise safely — not attempted this session, listed
as an unresolved issue. Every other file in the module is 84–100% covered;
the two sub-90% files (`config.py` 84%, `storage.py` 89%) are missing
coverage on default-value fallback branches and the (already-honest)
always-returns-0 `delete_user_data` path, not on anything safety-critical.

## Mobile (Flutter/Dart): could not be run

`apps/mobile/test/flavor_test.dart` (asserting `FlavorConfig.usesMockData`
is true only for `demo`) exists and was reviewed by hand for correctness,
but `flutter test` cannot execute in this sandbox — same root cause as the
Android build failure. First real run will be CI's `mobile-lint-test` job,
once this branch is pushed.

## Android (Kotlin): no tests exist yet

No JUnit/Robolectric test files were added this session for
`PhotoDuplicateScanner.kt`/`ContactsScanner.kt`/`UsageStatsAdviser.kt`.
These were requested by the product owner and are a real, acknowledged gap
— see `docs/product/real-android-mvp-unresolved-issues.md`, item #2, for
why they weren't written this session (would be unverified source code,
same "implemented but not tested" pattern already flagged, given this
sandbox has no JVM/Android toolchain reachable to run them against).
