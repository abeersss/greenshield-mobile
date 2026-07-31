# Real Android MVP — Implementation Evidence Matrix

Branch: `feature/real-android-mvp`. This is the honest, per-feature status
required by the real-Android-MVP milestone brief. **No feature is labelled
"complete" merely because a screen exists.** Allowed statuses only:
`Real and verified` / `Real but partially verified` / `Implemented but not
device-tested` / `Blocked` / `Simulated`.

As of this writing, **nothing in this table has been run on a physical
Android device or a real Android emulator, and the app has never compiled**
— proven, not assumed: a real, logged attempt this session to compile the
Android app failed at the very first step (the `flutter` tool cannot
download its own Dart SDK from this sandbox's network — see
`build-attempt-log-2026-07-31.txt` for the exact command and exact error).
Every "Real" claim below is backed by either (a) an automated test that
actually ran in this sandbox and passed, or (b) source code written against
real Android/Google APIs that has NOT yet been compiled or executed
anywhere. Those two cases are marked very differently in the Status column
on purpose — do not read "Real" as "device-verified." A consolidated
security review, performance-metrics report, test-results/coverage report,
and unresolved-issues list live alongside this file — see the Verification
Artifacts section at the bottom.

| # | Feature | Real data source | Implementation files | Permissions | Backend endpoint | Automated tests | Physical-device test | Screenshot evidence | Known limitations | Status |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Duplicate/similar photo detection | `MediaStore.Images` via `ContentResolver` query (staging/production only) | `android-overlay/.../PhotoDuplicateScanner.kt`, `lib/data/real_clean_repository.dart`, `lib/screens/photo_groups_screen.dart` | `READ_MEDIA_IMAGES` (API 33+), `READ_EXTERNAL_STORAGE` maxSdk 32 | none (fully on-device: SHA-256 exact match + aHash perceptual hash) | None written for the Kotlin hashing/grouping logic itself (no JVM/Robolectric harness set up this sprint) | Not run | None | Not compiled or run anywhere; no test dataset (exact/renamed/compressed/cropped/screenshot/corrupt) has been exercised yet — this is the single largest gap vs. the brief's Workstream 1 test requirement | **Implemented but not device-tested** |
| 2 | Duplicate contact detection & merge | `ContactsProvider` via `ContentResolver` query + `ContentProviderOperation` batch merge | `android-overlay/.../ContactsScanner.kt`, `lib/data/real_clean_repository.dart`, `lib/screens/duplicate_contacts_screen.dart` | `READ_CONTACTS` (scan start only), `WRITE_CONTACTS` (merge confirm only) | none (on-device only; no contact data leaves the device) | None written for the Kotlin normalization/matching logic | Not run | None | Arabic/English normalization and Kuwait phone-format handling are written but have not been exercised against the exact test names/numbers the brief specifies (`عبير الشمري` / `د. عبير الشمري` / `Abeer Alshammari` / etc.) — no automated or manual test has confirmed they actually cluster correctly | **Implemented but not device-tested** |
| 3 | Unused-app adviser | `UsageStatsManager` + `AppOpsManager` + `PackageManager` | `android-overlay/.../UsageStatsAdviser.kt`, `lib/screens/unused_apps_screen.dart` | `PACKAGE_USAGE_STATS` (special access, not runtime permission) | none | None | Not run | None | OEM-specific Usage Access restrictions (common on Samsung/Xiaomi) are not handled per-OEM, only the stock AOSP flow; exclusion list (GreenShield/launchers/core system) is hand-written and unverified against a real device's actual installed-package list | **Implemented but not device-tested** |
| 4 | QR/barcode scanning | Live camera via `mobile_scanner` (ML Kit) | `lib/screens/qr_scanner_screen.dart` | `CAMERA` | none for decode (on-device ML Kit); decoded payload is sent to the URL-analysis endpoint below only after user confirms | None (no widget test added for the real scanner path) | Not run | None | Gallery-image QR scanning (vs. live camera only) was not implemented this pass; low-light behavior, permission-denial UX, and torch/camera-switch controls are written but unexercised; `mobile_scanner: ^5.2.3` version was chosen from prior knowledge — this sandbox has no network access to pub.dev to confirm it resolves, so `flutter pub get` in CI is the first real check | **Implemented but not device-tested** |
| 5 | URL / link safety analysis | Real staging backend (`services/analysis-api`) — rule-based heuristics, no hardcoded verdicts | `services/analysis-api/app/core/url_analysis.py`, `redirect_resolver.py`, `lib/data/real_protect_repository.dart` | `INTERNET` | `POST /v1/analyze/url` | **12/12 passing** (`tests/test_url_analysis.py`) + 11/11 SSRF-safety tests (`tests/test_redirect_resolver.py`, added after this session's security review found 0% coverage there) + exercised via API-level tests (`tests/test_api.py`) | Not run (mobile→backend integration only exercised via `curl` in CI's smoke test, not from an actual app build) | CI smoke-test log only (`docker logs` + curl assertions in `.github/workflows/ci.yml`) — no screenshot | No threat-intelligence or domain-age provider is wired in (none is licensed yet) — every response says so honestly via `limitations[]`/`provider_results[]` rather than pretending; Redis-backed distributed rate limiting not yet built (in-memory, single-instance only); **no authentication on this endpoint** — see security review finding #1; endpoint is unauthenticated and callable by anyone reaching the staging URL | **Real and verified** (backend logic); mobile-side integration is **Implemented but not device-tested** |
| 6 | Arabic/English scam-text analysis | Same backend, rule-based, 13 scam categories | `services/analysis-api/app/core/text_analysis.py` | `INTERNET` | `POST /v1/analyze/text` | **9/9 passing** (`tests/test_text_analysis.py`) | Not run | None | Category list is heuristic/keyword-pattern based, not ML-based — recall against novel phrasing not covered by the patterns is unmeasured | **Real and verified** (backend logic); mobile-side integration is **Implemented but not device-tested** |
| 7 | Build flavors (demo/staging/production) | N/A — build configuration | `lib/config/flavor.dart`, `lib/main_demo.dart`/`main_staging.dart`/`main_production.dart`, `android-overlay/` Gradle flavor insertion (`scripts/apply_android_overlay.py`) | N/A | N/A | `test/flavor_test.dart` passes **in source review** but has not actually been run by `flutter test` in this sandbox (no Flutter SDK here — first real run is CI's `mobile-lint-test` job) | Not run | None | The three-flavor Gradle build has never actually compiled — `apply_android_overlay.py` was tested against 2 hand-built fixture files simulating Flutter's Groovy and Kotlin-DSL template output, not against real `flutter create` output | **Implemented but not device-tested** |
| 8 | No-localhost-in-staging guard | N/A | `lib/config/app_config.dart` (`assertAnalysisApiConfigured()`) | N/A | N/A | Not covered by an automated test this sprint (should be added: construct with an empty/localhost URL and assert it throws) | Not run | None | Logic is straightforward (string check) but genuinely untested — a test gap, not just a device-test gap | **Implemented but not device-tested** |
| 9 | Share-to-GreenShield | — | — | — | — | — | — | — | Not started this sprint (Workstream 6, scoped for Sprint 2 of this milestone) | **Blocked** (not started) |
| 10 | Firebase Crashlytics | — | — | — | — | — | — | — | Not started — requires a real Firebase project created in a console this sandbox cannot access | **Blocked** |
| 11 | Physical-device validation (all features) | — | — | — | — | — | — | — | Requires the product owner's own physical Android device(s); explicitly, per the brief, "Chrome/emulator alone is not evidence of completion" | **Blocked** |
| 12 | Google Play closed testing | — | — | — | — | — | — | — | Requires the product owner's own Google Play Console account, signing keystore, and ≥12 opted-in testers for 14 continuous days (personal accounts created after 13 Nov 2023) — no testers have been invited or assumed | **Blocked** |
| 13 | WhatsApp Security Center / Notifications / Safety Score screens | N/A (out of the ten Workstreams) | `lib/data/repositories.dart` — `RepositoryProvider.whatsApp`/`.notifications`/`.safetyScore` now throw `UnimplementedError` outside the `demo` flavor | N/A | N/A | N/A | N/A | N/A | Deliberately left unimplemented rather than faked — these screens still work in the `demo` flavor only; staging/production builds will show the app's own `RepositoryErrorState` if these screens are reached, since no real backend for them exists yet | **Blocked** (out of scope for this milestone; not silently mocked) |

## What "Real and verified" actually means here

Only rows 5 and 6's **backend logic** carry that status, and only because
this sandbox could genuinely execute Python — 43 automated tests ran and
passed (`PYTHONPATH=. python3 -m pytest tests/ -v` → `43 passed in 1.19s`,
88% statement coverage), including a live SSRF-safety check that resolved
real DNS to prove loopback/private/metadata addresses are rejected before
any request is made. Every other "Real" building block below that line —
the Kotlin native code, the Gradle flavors, the mobile↔backend wiring, the
QR scanner — is **real, reviewable source code written against genuine
Android/Google/HTTP APIs**, but has not yet been compiled, run, or seen by
a physical device. The first real compilation check for the Kotlin/Gradle
side is the CI job `mobile-android-flavors`, which this sandbox cannot
execute locally — proven this session, not just assumed (see
`build-attempt-log-2026-07-31.txt`) — its result must be checked after this
branch is pushed.

## Verification artifacts produced this session (build-verification pass)

- `build-attempt-log-2026-07-31.txt` (repo root) — the real, logged attempt
  to compile the Android app: exact commands, exact failures, root cause.
- `docs/product/real-android-mvp-test-results-and-coverage.md` — full test
  results and per-file coverage breakdown (backend only — nothing
  Flutter/Kotlin could be run).
- `docs/security/real-android-mvp-security-review.md` — manual security
  review with real, executed findings (not just code-reading), including a
  new SSRF-safety test suite added to close a real coverage gap.
- `docs/product/real-android-mvp-performance-metrics.md` — an in-process
  backend latency benchmark and an honest list of what could not be
  measured (everything Android-side).
- `docs/product/real-android-mvp-unresolved-issues.md` — the full
  consolidated gap list, split by "blocked on sandbox network policy" vs.
  "real gaps found by review, fixable once unblocked" vs. "explicitly out
  of scope for this milestone."

## Mock services audited and their disposition (as requested at the start of this milestone)

- `MockCleanRepository` / `MockProtectRepository` — retained, but now
  constructible **only** when `FlavorConfig.usesMockData` is true (i.e. only
  the `demo` flavor), enforced by `RepositoryProvider` and
  `test/flavor_test.dart`.
- `MockWhatsAppRepository` / `MockNotificationsRepository` /
  `MockSafetyScoreRepository` — retained for `demo` only; staging/production
  now throw `UnimplementedError` instead of silently serving mock data,
  since no real implementation exists and none of the three is in scope for
  this milestone's ten Workstreams.
- The `DemoBanner` widget and `SimulatedTag` badge (previously shown
  unconditionally on every screen) were found, mid-session, to still render
  in a hypothetical non-demo build and were gated on `FlavorConfig.isDemo` /
  `finding.isSimulated` respectively — this was a real bug that would have
  shown "Results are simulated" over genuine staging results.

## Immediate next steps (not yet done)

1. **Push this branch — this is the actual blocker for everything else.**
   This sandbox cannot push to GitHub (`could not read Username for
   'https://github.com': terminal prompts disabled`), and cannot compile
   Flutter/Android itself (network-blocked, proven this session). The only
   real compiler available for this codebase is GitHub Actions CI, which
   has never run against this branch. Needs the product owner to either
   push this branch themselves or provide a way for this session to
   authenticate to GitHub.
2. Once CI is green: add JVM-level unit tests for `PhotoDuplicateScanner.kt`
   / `ContactsScanner.kt` / `UsageStatsAdviser.kt` (Robolectric or a plain
   JUnit harness against extracted pure functions), instrumentation tests
   for permissions, and an integration test for the QR scanner — requested
   by the product owner, held off this session per the explicit instruction
   not to write more source until the build is proven, and because this
   sandbox has no JVM/Android toolchain to verify them against anyway.
3. Close the security-review findings, starting with #1 (no authentication
   on any `analysis-api` endpoint) — see the security review doc.
4. Obtain a physical Android device (Samsung + Pixel/emulator minimum per
   the brief) to run the exhaustive feature test list and populate the
   Physical-device test / Screenshot evidence columns above — currently
   blocked on hardware this sandbox does not have.
5. Sprint 2 (Share-to-GreenShield, full permission architecture) and Sprint
   4/5 (Crashlytics, security/privacy review, release AAB, Play closed
   testing) have not been started.
