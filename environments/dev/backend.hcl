# Fill in from `terraform -chdir=bootstrap output`
bucket       = "REPLACE_ME-tfstate-ACCOUNT_ID"
key          = "ai-platform/dev/terraform.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true # S3-native state locking (Terraform >= 1.10), no DynamoDB needed
