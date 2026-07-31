variable "environment" {
  description = "Deployment environment name (dev, staging, prod)"
  type        = string
}

variable "region" {
  description = "Primary cloud region. Final choice pending data-residency review in docs/privacy/privacy-impact-assessment.md."
  type        = string
  default     = "eu-central-1" # placeholder — revisit against GCC data-residency expectations before prod
}

variable "project_tags" {
  description = "Common resource tags"
  type        = map(string)
  default = {
    project = "greenshield-mobile"
    owner   = "green-trust-ai"
  }
}

# ---------------------------------------------------------------------------
# Domain/service map — see docs/product/domain-and-service-map.md for the
# canonical reference. Primary domain (cyberabeer.com) is an existing domain
# already owned by the product owner; GreenShield uses a subdomain of it plus
# a few shared paths/subdomains on the root domain. No separate domain is
# registered for this product. These variables exist now so the DNS/ingress
# module has its inputs ready the moment the Risk R1 hosting decision closes
# — no DNS records or certificates are provisioned by this Terraform yet
# (see main.tf).

variable "root_domain" {
  description = "Existing primary domain, already owned by the product owner. Never register a new one."
  type        = string
  default     = "cyberabeer.com"
}

variable "product_website_domain" {
  description = "GreenShield product website"
  type        = string
  default     = "greenshield.cyberabeer.com"
}

variable "api_domain" {
  description = "Production API Gateway public domain"
  type        = string
  default     = "api.greenshield.cyberabeer.com"
}

variable "api_staging_domain" {
  description = "Staging API Gateway public domain"
  type        = string
  default     = "api-staging.greenshield.cyberabeer.com"
}

variable "support_domain" {
  description = "Support portal, shared across the cyberabeer brand"
  type        = string
  default     = "support.cyberabeer.com"
}

variable "status_domain" {
  description = "Service status page, shared across the cyberabeer brand"
  type        = string
  default     = "status.cyberabeer.com"
}
