# Infrastructure — Terraform baseline

No cloud resources are provisioned by this baseline yet — it establishes structure, remote-state convention, and variable contracts so real resources (API Gateway compute, Postgres, Redis, object storage, sandbox-worker orchestration) can be added without re-deciding conventions each time. Local development does not need any of this — it uses `infrastructure/docker/docker-compose.dev.yml` instead (Postgres + Redis containers, no cloud account required).

## Layout

- `main.tf` — provider and module wiring (currently empty module calls, to be filled in once a cloud account/region is confirmed).
- `variables.tf` — shared input variables (environment name, region, project tags).
- `backend.tf` — remote state backend configuration (placeholder; exact backend/bucket to be finalized with DevSecOps and Legal per data-residency requirements in the Privacy Impact Assessment).
- `environments/dev.tfvars.example` — example dev-environment variables; copy to `dev.tfvars` (gitignored) once the hosting decision is confirmed.
- `modules/managed-postgres/`, `modules/managed-redis/` — Sprint 2 stubs (variables only, no resources) documenting what each managed service must provide once activated; deliberately not wired into `main.tf` yet, and not provider-specific, pending the Risk R1 hosting decision.

## Why no resources yet

Provisioning real cloud infrastructure before the legal entity and hosting region are confirmed (Risk R1, and the data-residency question in the Privacy Impact Assessment) would bake in a decision nobody has approved. This baseline exists so that once that decision lands, standing up dev/staging/prod is a matter of filling in `main.tf` module calls and `backend.tf`, not inventing structure under time pressure.

## Principles carried from the architecture

- No secrets in `.tfvars` committed to source control — use the CI/CD secret store.
- Object storage used for file-analysis quarantine must have lifecycle rules enforcing automatic expiry (see Threat Model and Privacy Impact Assessment retention requirements).
- Sandbox-worker compute must be provisioned with no default network egress.
