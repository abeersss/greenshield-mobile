# Sprint Log

Living record of each sprint's objective, deliverables, and unresolved issues, per the project's 13-step sprint cycle in `CONTRIBUTING.md`.

## Sprint 0 — Phase 0 Foundations (complete)

**Objective:** Establish feasibility, compliance posture, MVP scope, architecture direction, and repository scaffold before any feature code.

**Delivered:** `docs/product/phase0-foundations.md` (executive summary, assumptions, Android/iOS feasibility matrix, WhatsApp capability/limitation matrix, MVP scope, out-of-scope list, permission-matrix summary, high-level architecture, technology-stack decision, user journeys, screen inventory, data-flow overview, top-20 risk register, 12-week roadmap, repo structure), plus the initial monorepo scaffold and governance files (`README.md`, `SECURITY.md`, `CONTRIBUTING.md`, `CODEOWNERS`, `LICENSE`).

**Unresolved issues carried forward:** legal entity confirmation for store accounts (Risk R1), trademark clearance (Risk R2), final hosting region for data residency.

## Sprint 1 — Compliance depth, design foundations, repo bootstrap (complete)

**Objective:** Deepen the compliance/privacy/security documentation the brief requires before implementation, establish design-system and localization foundations, and stand up the first runnable skeletons for the API Gateway, Authentication service, CI pipeline, Terraform baseline, and Flutter app shell.

**Delivered:**
- `docs/compliance/feature-compatibility-matrix.md` — full per-feature platform classification.
- `docs/compliance/permission-matrix.md` — full permission-by-permission detail (exact APIs, retention, rejection risk, alternatives).
- `docs/compliance/app-store-google-play-compliance-matrix.md` — policy risk / limitation / compliant alternative / required declaration / legal-review-needed per sensitive feature.
- `docs/privacy/privacy-impact-assessment.md` — data inventory, lawful basis, minimization, child-safety, cross-border, user-rights implementation.
- `docs/security/threat-model.md` — STRIDE across client/gateway/sandbox-workers/threat-intel/WhatsApp-OCR flow, plus a LINDDUN-informed privacy-threat pass.
- `docs/product/mobile-safety-score-model.md` — the exact, explainable scoring model (weights, bands, non-signals, explainability UI contract).
- `packages/design-system/tokens.json` — provisional color/typography/spacing/motion/iconography tokens, RTL-aware by construction.
- `packages/localization/lib/l10n/{app_en,app_ar}.arb` and `docs/product/arabic-localization-guide.md` — RTL layout rules, mixed-content handling, numeral/date/phone conventions, Gulf/Kuwaiti scam-terminology glossary.
- `.github/workflows/ci.yml` — secret scanning, per-service lint/test/SCA, Flutter analyze/test, SBOM generation.
- `infrastructure/terraform/` — baseline structure and variable contracts (no live resources yet; backend intentionally commented out pending region/entity decisions).
- `services/api-gateway` and `services/authentication` — runnable NestJS skeletons with a `/health` endpoint each, global validation pipe, baseline rate limiting.
- `apps/mobile` — Flutter app shell: six-tab navigation, full Arabic/English localization wiring, provisional theme from the design tokens, and a widget test asserting both the six-tab structure and the RTL default.

**Explicitly not done this sprint (by design, not oversight):**
- No actual detection logic (photo hashing, contact matching, URL/file analysis) yet — that starts Sprint 6 per the roadmap, once native platform modules exist to build on.
- Native `android/`/`ios/` platform folders are intentionally not yet generated (see `apps/mobile/README.md`) — deferred to Sprint 6 so they're written around real entitlements rather than boilerplate-then-modified.
- Terraform has no live resources; nothing is deployed.
- No SAST/DAST tooling wired into CI yet (flagged for Sprint 2+ once there's meaningful service surface area to scan).

**Unresolved issues carried forward:** same as Sprint 0, plus: Network Extension/Content Filter entitlement request to Apple has not been filed yet (needed before Phase 2 iOS network-protection work); threat-intelligence and breach-data vendor selection/contracting has not started (needed before Sprint 8).

## Sprint 2 — Real service wiring, dev environment, vendor selection (complete)

**Objective:** Wire real routing between the API Gateway and Authentication service (guest-mode session issuance end to end), stand up a local dev environment with Postgres/Redis, and complete the threat-intelligence/breach-data vendor selection research the brief requires before any integration.

**Delivered:**
- `docs/compliance/threat-intelligence-vendor-selection.md` — researched, current (July 2026) pricing/licensing comparison of Google Web Risk, IPQualityScore, VirusTotal's commercial API, PhishTank, and Have I Been Pwned, with a recommended contracting order and explicit rejection of Google Safe Browsing v4 and the free URLhaus tier as commercially non-viable for GreenShield (both explicitly non-commercial/fair-use-restricted per their own published terms).
- `docs/compliance/third-party-processor-register.md` — living register tracking every external data processor, gated on commercial-terms review, DPA-on-file, and legal sign-off before any production call.
- **Authentication service:** real guest-mode token issuance (`POST /auth/guest`), server-side token validation with revocation support (`POST /auth/validate`), `UserEntity`/`SessionEntity` TypeORM models, an initial Postgres migration (`migrations/0001_init.sql`), and unit tests — all passing.
- **API Gateway:** a real internal HTTP client to the Authentication service (`AuthClientService`), a `JwtAuthGuard` that validates every protected request against it (fail-closed on any downstream error), a client-facing `POST /session/guest` proxy endpoint, a sample protected `GET /me` route, and an aggregated `/health` endpoint that now reports `degraded` if the Authentication service is unreachable — all wired with passing unit tests.
- `infrastructure/docker/docker-compose.dev.yml` plus Dockerfiles for both services — a one-command local environment (Postgres + Redis + both services) that exercises the guest-session flow end-to-end.
- `infrastructure/terraform/environments/dev.tfvars.example` and stub `modules/managed-postgres` / `modules/managed-redis` — documented but deliberately not instantiated, pending the Risk R1 hosting/entity decision.

**Verified, not just written:** both services' dependencies were installed, `tsc --noEmit` type-checked clean, `nest build` succeeded, and all unit tests passed (3/3 Authentication, 5/5 API Gateway) before this sprint was marked complete.

**Post-Sprint-2 live verification (same day, prompted by "how do I test this"):** rather than just re-describing the code, the full stack was actually run — local Postgres and Redis started, both services launched with `nest start`, and the guest-session flow exercised live with `curl`. This caught two real bugs that unit tests (which mock the repository layer) had not: (1) the API Gateway's `ValidationPipe` needs `class-validator`/`class-transformer`, which had only been added to the Authentication service's `package.json`, not the Gateway's — fixed by adding both there too; (2) `SessionEntity`/`UserEntity` used camelCase TypeScript property names with no explicit `@Column({ name: ... })` mapping, so TypeORM tried to write to columns like `"userId"` while `migrations/0001_init.sql` created snake_case columns like `user_id` — every guest-session request failed with a 500 until this was fixed by adding explicit snake_case column-name mappings to both entities. Both fixes are in this delivery. This is exactly why the sprint cycle's step 7 ("integration tests where possible") matters even when unit tests are green — recorded here rather than glossed over, per the project's "do not conceal technical limitations" rule.

**Post-Sprint-2 CI hardening (same day, prompted by pushing the repo to GitHub for real):** the local git repository was pushed to `github.com/abeersss/greenshield-mobile` and GitHub Actions run against the real CI pipeline for the first time (previously the workflow file existed but had never executed against actual runners). This is a stronger check than local verification because it runs on a clean checkout with no locally-installed dependencies or cached state to paper over gaps. It surfaced four more real bugs, none of which local testing or unit tests had caught:

1. **Backend matrix failure on unscaffolded services.** The CI matrix runs lint/test/SCA across all seven planned backend services, but five of them (`url-analysis`, `file-analysis`, `threat-intelligence`, `notifications`, `subscriptions`) don't have any code yet by design — Sprint 2 only built `api-gateway` and `authentication`. The workflow had no graceful handling for a service with no `package.json`, so `npm ci` failed outright, and the default `fail-fast: true` then cancelled the in-progress jobs for the two real services too. Fixed by adding a "check if service is scaffolded" step that detects a missing `package.json` and skips the remaining steps with a clear `::notice::` annotation instead of failing, and by setting `fail-fast: false` so one expected skip can't cancel unrelated passing jobs.
2. **Missing ESLint configuration in both real services.** `npm run lint` failed in CI (exit code 2, "ESLint couldn't find a configuration file") for both `api-gateway` and `authentication` — neither had an `.eslintrc.json` committed, since local development had been using editor-integrated linting that didn't need one. Fixed by adding an explicit `.eslintrc.json` to each service; `authentication` was also missing the `@typescript-eslint/eslint-plugin` and `@typescript-eslint/parser` devDependencies it needed to use that config.
3. **Flutter `pub get` failure from an `intl` version conflict.** `pubspec.yaml` pinned `intl: ^0.19.0`, but the Flutter SDK version the CI runner uses ships a `flutter_localizations` that requires `intl 0.20.2` exactly — a mismatch that only shows up on a real `flutter pub get` against the actual SDK, not from reading the code. (This sandbox's network allowlist blocks the Google Cloud Storage host Flutter needs to download its own SDK, so this fix could not be verified locally before pushing — only the CI run itself confirmed it.) Fixed by widening the constraint to `^0.20.2`, matching GitHub's own suggested resolution.
4. **Wrong import path for the generated localization file.** Once `pub get` succeeded, `flutter analyze` failed with "Target of URI doesn't exist: 'app_localizations.dart'" in `main.dart`. `l10n.yaml` sets `arb-dir: lib/l10n` with `synthetic-package: false` and no `output-dir` override, so `flutter gen-l10n` writes the generated file to `lib/l10n/app_localizations.dart`, not next to `main.dart` as the original import assumed. Fixed by correcting the import to `l10n/app_localizations.dart`.

All four fixes were pushed as separate commits, each followed by watching the resulting Actions run through to completion rather than assuming the fix worked — the final run (`0f67ad0`) passed cleanly end to end: backend matrix (7/7, including the five expected "not yet scaffolded" skips), secret scanning (no leaks), Flutter analyze & test, and SBOM generation, in 1m48s total. This is the same "verify live, don't just assert" discipline as the Sprint 2 local-testing pass, applied to the CI environment instead of a local one — recorded here per the project's "do not conceal technical limitations" rule.

A separate, non-blocking finding from this pass: `npm audit --audit-level=high` reports 56–58 known vulnerabilities across both services (mostly transitive, via `@nestjs/cli`'s webpack/inquirer dependency chain), split roughly 3 low / 14 moderate / 39–41 high. CI intentionally does not fail the build on this yet (`|| true`) at this sprint stage per the Sprint 1 design, but it is a real item that should not stay silent — recommend a dependency-audit pass once Sprint 3's feature work is in and before any production deployment.

**Explicitly not done this sprint:** no cloud resources provisioned (Terraform modules remain stubs); no email/Apple/Google sign-in yet (guest mode only); no actual threat-intelligence vendor contracted yet — this sprint completed the research and recommendation, contracting is a follow-up business step once Legal reviews each vendor's DPA; SAST/DAST still not in CI (tracked from Sprint 1, still waiting on enough service surface area); dependency vulnerabilities surfaced by `npm audit` (see above) not yet remediated.

**Unresolved issues carried forward:** legal entity/hosting-region decision (Risk R1), trademark clearance (Risk R2), Apple Network Extension entitlement request not filed, vendor DPAs not yet reviewed by Legal, `npm audit` findings (56–58 vulnerabilities, mostly transitive) not yet remediated.

**Next sprint (Sprint 3, per roadmap):** Design system tokens continue toward real Flutter theming (light/dark, accessibility contrast pass), email sign-in added to the Authentication service, and — if the product owner confirms the hosting decision — first real Terraform apply into a dev cloud environment.
