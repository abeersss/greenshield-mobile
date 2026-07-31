# Domain & Service Map

**Status:** Confirmed by the product owner. This is the canonical reference for every public domain, URL, and email address GreenShield uses. Any code, config, Terraform variable, or store-listing field that needs one of these values must read it from configuration (an environment variable, a `.tfvars` file, or a build-time `--dart-define`) — never hardcode a literal domain string in application source. This rule is enforced in code review and is why every value below has a "Configured via" column.

**Primary domain:** `cyberabeer.com` — an existing domain already owned by the product owner. GreenShield does not register or own a separate domain; it uses a subdomain of `cyberabeer.com` plus a handful of shared paths/subdomains on the root domain. No other domain is assumed, purchased, or referenced anywhere in this project.

## 1. Public endpoints

| Purpose | Value | Configured via | Notes |
|---|---|---|---|
| Product website | `https://greenshield.cyberabeer.com` | `PRODUCT_WEBSITE_URL` (API Gateway env) | GreenShield-specific marketing/product site. Building/hosting this site is outside this repo — this project only ever *references* the URL, e.g. in CORS allowlists and the `/config/app-links` endpoint below. |
| Production API | `https://api.greenshield.cyberabeer.com` | `API_PUBLIC_URL` (API Gateway env); mobile build via `--dart-define=API_BASE_URL=...` | The publicly reachable API Gateway in production. Not provisioned yet — DNS/ingress wiring is a Terraform task gated on the Risk R1 hosting decision (`docs/product/phase0-foundations.md` §13). |
| Staging API | `https://api-staging.greenshield.cyberabeer.com` | Same env vars as above, set to the staging value in the staging deployment | Same code path as production; only the deployed value of `API_PUBLIC_URL`/`API_BASE_URL` differs. |
| Production analysis-api | `https://analysis.greenshield.cyberabeer.com` | Mobile build via `--dart-define=ANALYSIS_API_BASE_URL=...` (see `lib/config/app_config.dart`) | The real-Android-MVP milestone's separate Python/FastAPI URL/text-analysis service (`services/analysis-api`) — deliberately NOT routed through the NestJS API Gateway for this MVP slice; see that service's README for why. Not deployed yet — same Risk R1 hosting gate as the API Gateway. |
| Staging analysis-api | `https://analysis-staging.greenshield.cyberabeer.com` | Same env var, staging value | Same code path as production; `apps/mobile/android-overlay` asserts this is never `localhost`/`127.0.0.1` in a staging/production build (`AppConfig.assertAnalysisApiConfigured`). |
| Support | `https://support.cyberabeer.com` | `SUPPORT_URL` (API Gateway env) | Shared support surface across the `cyberabeer` brand, not GreenShield-specific. |
| Service status | `https://status.cyberabeer.com` | `STATUS_PAGE_URL` (API Gateway env) | |

## 2. Legal/policy pages (root domain, shared across the `cyberabeer` brand)

| Purpose | Value | Configured via |
|---|---|---|
| Privacy policy | `https://cyberabeer.com/privacy` | `PRIVACY_POLICY_URL` |
| Terms of service | `https://cyberabeer.com/terms` | `TERMS_URL` |
| Account deletion | `https://cyberabeer.com/delete-account` | `ACCOUNT_DELETION_URL` |
| Security disclosure | `https://cyberabeer.com/security` | `SECURITY_DISCLOSURE_URL` |

These pages are hosted on the product owner's existing `cyberabeer.com` web property, not built or served from this repo. This project's job is to reference the URLs correctly everywhere they're needed (store listing fields, in-app legal links, backend responses) — it does not generate or host the page content itself.

## 3. Email addresses

| Purpose | Value | Configured via |
|---|---|---|
| Support | `support@cyberabeer.com` | `SUPPORT_EMAIL` |
| Security disclosure | `security@cyberabeer.com` | `SECURITY_EMAIL` |
| Privacy/data-rights requests | `privacy@cyberabeer.com` | `PRIVACY_EMAIL` |
| Automated/transactional | `no-reply@cyberabeer.com` | `NO_REPLY_EMAIL` |

Not yet wired to an actual mail sender — the Notifications service (`services/notifications`) is still unscaffolded per the roadmap. These env vars exist now so the "from" address is configurable the moment that service is built, rather than being decided ad hoc later.

## 4. Where this is implemented

- **API Gateway** (`services/api-gateway`): all of the above are read from environment variables in `src/config/app-links.config.ts` and exposed to any client (mobile app, future web frontend) via `GET /config/app-links` — a single source of truth so the mobile app never needs its own hardcoded copy of these URLs. See `.env.example` for the full variable list. `CORS_ALLOWED_ORIGINS` (comma-separated) controls which browser origins may call the API; unset by default (safe for a native-mobile-only client), set to `https://greenshield.cyberabeer.com` in production.
- **Mobile app** (`apps/mobile`): the one thing that *cannot* come from the Gateway at runtime is the Gateway's own address — the app needs to know where to send its first request. `API_BASE_URL` is a build-time value via `--dart-define`, read in `lib/config/app_config.dart`. No other domain appears anywhere in the Dart source; every other link (privacy, terms, support, etc.) is expected to come from `/config/app-links` once the Profile & Settings screens that need them are built (Sprint 5+ per the roadmap — they're still placeholders today).
- **Terraform** (`infrastructure/terraform`): `variables.tf` carries the same domain values as Terraform variables, ready for the DNS/ingress module once the Risk R1 hosting decision is made. No DNS records or certificates are provisioned yet.
- **Local development** (`infrastructure/docker/docker-compose.dev.yml`): deliberately does **not** set these to the real `cyberabeer.com` values — they're left unset locally so `/config/app-links` returns `null` fields in dev, which is the honest answer (a local dev environment has no real support page or status page to link to).

## 5. Per-environment API base URL

| Environment | Value |
|---|---|
| Local development | `http://localhost:8080` (docker-compose) or whatever port the Gateway is run on directly |
| Staging | `https://api-staging.greenshield.cyberabeer.com` |
| Production | `https://api.greenshield.cyberabeer.com` |

This is the one domain-shaped value every environment sets differently, by design — it's how the same codebase and the same mobile app binary-per-flavor point at the right backend.
