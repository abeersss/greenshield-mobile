# Managed Postgres module stub. Intentionally not instantiated from the
# root module yet (see infrastructure/terraform/main.tf) — local development
# uses infrastructure/docker/docker-compose.dev.yml's Postgres container
# instead, so this module is only needed once a real dev/staging cloud
# environment is provisioned.
#
# When activated, this module must provision:
#   - A managed Postgres instance (version pinned to match
#     services/authentication's TypeORM driver compatibility)
#   - Automated encrypted backups
#   - Encryption at rest
#   - A private-network-only endpoint (no public IP)
#   - A dedicated least-privilege database user per service that needs it
#     (starting with `authentication`; `subscriptions` and others follow
#     their own schemas once those services exist)

variable "environment" {
  type = string
}

variable "region" {
  type = string
}

# Resource definitions intentionally omitted pending cloud-provider and
# account selection (Risk R1). Adding provider-specific resource blocks
# here before that decision would bake in a choice nobody has approved yet.
