# GreenShield Mobile

Bilingual (Arabic-first / English) mobile cybersecurity and device-cleaning application.

**Brand family:** Green Trust AI
**Owner:** Dr. Abeer Saleh Alshammari
**Status:** Sprint 2 — see [`docs/product/sprint-log.md`](docs/product/sprint-log.md) for current status and what's still pending.

See [`docs/product/phase0-foundations.md`](docs/product/phase0-foundations.md) for the executive summary, platform feasibility matrix, WhatsApp capability/limitation matrix, MVP scope, permission matrix, architecture, technology stack, user journeys, screen inventory, data-flow overview, risk register, and 12-week roadmap.

## Local development

```
docker compose -f infrastructure/docker/docker-compose.dev.yml up --build
```

Brings up Postgres, Redis, the Authentication service, and the API Gateway, wired together. Try the guest-session flow:

```
curl -X POST http://localhost:8080/session/guest
# → { "accessToken": "...", "expiresAt": "...", "sessionType": "guest" }

curl -H "Authorization: Bearer <accessToken>" http://localhost:8080/me
# → { "subject": "guest:<jti>" }
```

The Flutter client (`apps/mobile`) and its native modules aren't wired to the backend yet — that starts Sprint 5-6 per the roadmap.

## Repository layout

- `apps/mobile` — Flutter client (shared UI/logic) with `android/` (Kotlin) and `ios/` (Swift) native modules.
- `apps/admin-portal` — future web administration portal (Phase 2+).
- `services/` — backend microservices (API gateway, auth, URL analysis, file analysis, threat intelligence, notifications, subscriptions).
- `packages/` — shared code (design system, localization, shared models, security core, API client).
- `infrastructure/` — Terraform, Docker, monitoring configuration.
- `docs/` — living product, architecture, privacy, compliance, security, and testing documentation.

## Non-negotiable product constraints

These constraints apply to every contribution, in every sprint, without exception:

1. No claim of full-device iOS antivirus/malware scanning — iOS sandboxing does not permit it.
2. No continuous or automatic access to WhatsApp's linked-device list, message content, or encrypted conversations without an official, authorized, consented API.
3. No private/undocumented OS or platform APIs, no root/jailbreak requirement, no Accessibility Service misuse, no surveillance techniques.
4. No automatic deletion or modification of photos, videos, contacts, messages, or applications — every action is user-confirmed.
5. No "malware"/"confirmed malicious" verdict without sufficient supporting evidence; risk level and confidence level are always shown separately.
6. No unlicensed threat-intelligence feed usage, no secrets in source control, no API keys embedded in client binaries, no store-billing bypass.

See `SECURITY.md` for the security disclosure process and `CONTRIBUTING.md` for the development workflow.
