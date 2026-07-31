# Real Android MVP — Unresolved Issues

Consolidated list, as requested, after the Sprint 5 build-verification pass.
Grouped by whether *this sandbox* can close the gap or whether it's blocked
on something only the product owner can provide (hardware, accounts,
credentials).

## Blocked on sandbox network policy (cannot be fixed by writing code)

1. **No compiled build, no APK, no `flutter analyze`/`flutter test` run.**
   Proven this session: the `flutter` tool cannot even bootstrap in this
   sandbox — `flutter --version` fails trying to download the Dart SDK from
   `storage.googleapis.com` (HTTP 403 from the sandbox's egress proxy). Full
   log: `build-attempt-log-2026-07-31.txt`. Every host a real Android/
   Flutter build needs (`storage.googleapis.com`, `dl.google.com`,
   `maven.google.com`, `repo.maven.apache.org`, `services.gradle.org`,
   `plugins.gradle.org`) returns 403. This is an infrastructure limitation
   of the sandbox's network allowlist, not a code defect.
2. **No Kotlin unit tests could be written *and verified* this session.**
   The product owner asked for unit tests covering photo hashing, duplicate
   grouping, Arabic contact normalization, and Kuwait phone-number
   normalization, plus instrumentation tests for permissions and an
   integration test for the QR scanner. All of these need either a JVM
   toolchain with JUnit (requires Maven Central, blocked) or the full
   Android/Gradle/instrumentation stack (also blocked). Writing them as
   unverified source right now would repeat the same "implemented but not
   tested" pattern already flagged across this milestone — holding off
   pending a decision on item #3 below, per the explicit instruction not to
   write more code until the build is proven.
3. **This branch has never been pushed, so the one real compiler this repo
   has access to (GitHub Actions CI) has never run against it.** Blocked on
   git push credentials in this sandbox (`could not read Username for
   'https://github.com': terminal prompts disabled`). This is the actual
   unblock for #1 and #2 — CI runs on GitHub-hosted runners with full,
   unrestricted access to every host listed above.
4. **No physical Android device, ADB, or phone-install mechanism exists in
   this environment.** There is no tool in this session that can install an
   APK on a phone or drive on-device testing (duplicate photos, duplicate
   contacts, QR scanner, Usage Access). This has to happen on hardware the
   product owner controls, once a real APK exists (from CI, once pushed).
5. **No pub.dev access**, so `mobile_scanner: ^5.2.3` / `http: ^1.2.2` in
   `pubspec.yaml` are still unconfirmed to resolve — `flutter pub get` in
   CI is the first real check.

## Real gaps found by this session's review, not blocked (fixable in source, once #3 above clears)

6. **No authentication on any `analysis-api` endpoint** — highest-priority
   finding from the security review (`docs/security/
   real-android-mvp-security-review.md`, finding #1). Every analyze/report/
   job/delete endpoint is currently callable by anyone who can reach the
   staging URL.
7. **`DELETE /v1/user/data` trusts a self-reported `X-User-Id` header** with
   no ownership proof (security review finding #3) — low-impact today since
   nothing is user-scoped yet, but must be closed before it is.
8. **CORS has no staging/production guard** — defaults to `*`, nothing
   fails startup if that's still true outside local dev (security review
   finding #5).
9. **Rate limiting is per-source-IP**, which misbehaves behind NAT/shared
   proxies in both directions (security review finding #2).
10. **`redirect_resolver.py`'s live-HTTP redirect-following path is still
    untested** (45% of that module remains uncovered even after this
    session's new SSRF tests — the untested part needs either live network
    or a mocked HTTP server).
11. **No SAST/dependency-vulnerability scanning** has run against the new
    Python or Kotlin code (CI doesn't have one yet — open since Sprint 1).
12. **Gallery-image QR scanning** was not implemented (camera-only this
    pass).
13. **Docker build for `analysis-api` has never actually built** in this
    sandbox (no Docker daemon here) — CI's `analysis-api-test` job is the
    first real check, also blocked on #3.

## Explicitly out of scope for this milestone (by design, not a bug)

14. Share-to-GreenShield (Workstream 6), Firebase Crashlytics (Workstream
    8), and Google Play closed testing (Workstream 10) have not been
    started — each needs the product owner's own accounts/hardware and
    comes after the build/device-testing blockers above clear, per the
    milestone's own execution order.
15. `WhatsAppRepository`/`NotificationsRepository`/`SafetyScoreRepository`
    have no real implementation and are out of this milestone's ten
    Workstreams — they now throw `UnimplementedError` outside the `demo`
    flavor rather than silently serving mock data (a deliberate choice, not
    an oversight).

## What this session could and did verify for real

- `services/analysis-api`: 43/43 automated tests passing (was 32; added 11
  new SSRF-safety tests this session — see
  `docs/security/real-android-mvp-security-review.md`), 88% statement
  coverage (was 83%).
- A real, logged attempt to compile the Android app, with the exact command
  and exact failure captured (`build-attempt-log-2026-07-31.txt`) —
  replacing prior sessions' untested assumption about network limits with
  concrete proof of exactly which hosts are blocked.
- A real (if narrow) in-process latency benchmark of the backend — see
  `docs/product/real-android-mvp-performance-metrics.md`.
- A manual security review covering both the new backend and the new
  mobile/Kotlin code, with several findings confirmed by actually running
  code (not just reading it) — see the security review doc.
