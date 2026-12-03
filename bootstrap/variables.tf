variable "aws_region" {
  description = "Region for the state bucket."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project short name."
  type        = string
  default     = "aiplat"
}

variable "github_repository" {
  description = "GitHub repo (owner/name) allowed to assume the CI deploy role. null = skip OIDC setup."
  type        = string
  default     = null
}

variable "ci_role_policy_arns" {
  description = "Managed policies for the CI deploy role. Scope these down; the platform needs IAM, VPC, S3, KMS, ECR, Bedrock, AgentCore, CloudWatch, SNS."
  type        = list(string)
  default     = []
}
