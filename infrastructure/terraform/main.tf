terraform {
  required_version = ">= 1.5.0"
}

# Module wiring is intentionally empty in Sprint 1. Modules are added as each
# service becomes deployable, in this order per the roadmap:
#   1. Networking + API Gateway compute
#   2. Postgres (accounts, subscriptions, audit logs, threat-intel cache)
#   3. Redis (rate limiting, sessions, queues)
#   4. Object storage (quarantine bucket, lifecycle-expiry enabled)
#   5. Sandbox-worker orchestration (no default egress)
#
# module "networking" {
#   source = "./modules/networking"
# }
