# Authentication Service

Handles guest-mode token issuance, Email/Apple/Google sign-in, passkeys (where supported), session/token lifecycle, session revocation, and account deletion.

## Sprint 2 status

Guest-mode token issuance is implemented end to end:

- `POST /auth/guest` — issues a JWT (30-day expiry) and records a revocable `sessions` row in Postgres. No `users` row is created — guest mode is deliberately account-less.
- `POST /auth/validate` — verifies signature, expiry, and that the session hasn't been revoked; called by the API Gateway's `JwtAuthGuard` on every protected request.
- `users` and `sessions` tables (see `migrations/0001_init.sql`), wired through TypeORM entities in `src/users/` and `src/sessions/`.

These two endpoints are internal-only — called by the API Gateway, never exposed directly to mobile clients (see the Threat Model's trust-boundary list).

Still pending, in this order per the roadmap: email sign-in → Apple/Google sign-in (Apple Sign-In is mandatory once any other third-party sign-in ships, per App Store Guideline 4.8) → passkeys → account deletion cascade.

Account deletion must cascade correctly to every other service (`subscriptions`, `notifications`, report history) per the Privacy Impact Assessment's deletion-SLA commitment — tracked as a cross-service integration test, not just a local delete, once those services exist.

## Run

```
npm install
cp .env.example .env   # set DATABASE_URL and JWT_SECRET
psql "$DATABASE_URL" -f migrations/0001_init.sql   # or run via docker-compose.dev.yml, which applies it automatically
npm run start:dev
```
