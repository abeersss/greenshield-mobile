# Managed Redis module stub — same status as ../managed-postgres/main.tf:
# not yet instantiated, local dev uses the docker-compose Redis container.
# Used in production for rate-limiting counters, session-adjacent caches,
# and queue state (never for personal content — see the Threat Model's
# information-disclosure mitigations).

variable "environment" {
  type = string
}

variable "region" {
  type = string
}

# Resource definitions intentionally omitted pending cloud-provider and
# account selection (Risk R1).
