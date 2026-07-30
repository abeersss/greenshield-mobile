# Placeholder remote-state backend. Do not point this at a real bucket/table until
# the hosting region and account are finalized (see Risk R1 and the data-residency
# note in docs/privacy/privacy-impact-assessment.md). Left commented intentionally
# so `terraform init` does not silently create state in an unreviewed location.

# terraform {
#   backend "s3" {
#     bucket         = "greenshield-mobile-tfstate-REPLACE-ME"
#     key            = "global/terraform.tfstate"
#     region         = "REPLACE-ME"
#     dynamodb_table = "greenshield-mobile-tf-locks"
#     encrypt        = true
#   }
# }
