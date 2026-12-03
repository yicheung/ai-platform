output "state_bucket" {
  description = "Put this in environments/*/backend.hcl as `bucket`."
  value       = aws_s3_bucket.state.id
}

output "state_kms_key_arn" {
  description = "KMS key encrypting state."
  value       = aws_kms_key.state.arn
}

output "github_deploy_role_arn" {
  description = "Role for GitHub Actions (set as AWS_DEPLOY_ROLE_ARN repo variable)."
  value       = try(aws_iam_role.github_deploy[0].arn, null)
}
