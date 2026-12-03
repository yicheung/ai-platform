variable "name_prefix" {
  description = "Prefix for bucket names (<prefix>-<bucket>-<account_id>)."
  type        = string
}

variable "buckets" {
  description = "Logical bucket names to create."
  type        = set(string)
  default     = ["knowledge-base", "agent-artifacts", "logs"]
}

variable "kms_key_arn" {
  description = "KMS key for SSE-KMS."
  type        = string
}

variable "bedrock_logging_bucket" {
  description = "Logical bucket that Bedrock model invocation logging may write to (null to disable)."
  type        = string
  default     = "logs"
}

variable "force_destroy" {
  description = "Allow deleting non-empty buckets (dev only)."
  type        = bool
  default     = false
}

variable "noncurrent_version_expiration_days" {
  description = "Days to keep noncurrent object versions."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
