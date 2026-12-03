# Fill in from `terraform -chdir=bootstrap output`
bucket       = "REPLACE_ME-tfstate-ACCOUNT_ID"
key          = "ai-platform/staging/terraform.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true
