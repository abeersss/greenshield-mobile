# API Gateway

Entry point for all client traffic. Responsibilities: authentication/authorization delegation to the `authentication` service, request validation (whitelist-only DTOs), rate limiting, and routing to internal services (`url-analysis`, `file-analysis`, `threat-intelligence`, `notifications`, `subscriptions`).

## Sprint 2 status

Real routing to the Authentication service is wired in:

- `POST /session/guest` — proxies to the Authentication service's guest-token issuance; this is the endpoint the mobile client calls on first open when the user hasn't signed in.
- `GET /me` — sample protected route guarded by `JwtAuthGuard`, which validates every bearer token against the Authentication service on each request (fail-closed on any downstream error).
- `GET /health` — now aggregates: reports `degraded` if the Authentication service is unreachable, not just its own liveness.

Deliberate Sprint 2 trade-off: `JwtAuthGuard` validates remotely (one extra network hop per protected request) rather than verifying the JWT signature locally, so that session revocation takes effect instantly everywhere. A cached/JWKS-based local-verification path is a Sprint 3+ performance optimization, not a correctness fix.

Still pending: routing to `url-analysis`, `file-analysis`, `threat-intelligence`, `notifications`, and `subscriptions` — added as each of those services gets its own skeleton.

## Run

```
npm install
cp .env.example .env   # set AUTH_SERVICE_URL
npm run start:dev
```

Or bring up the Gateway together with the Authentication service, Postgres, and Redis via `infrastructure/docker/docker-compose.dev.yml`.
