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
