variable "name" {
  description = "Name for the code interpreter and its role. Hyphens become underscores in the interpreter name."
  type        = string
}

variable "description" {
  description = "Code interpreter description."
  type        = string
  default     = "Sandbox for agent-generated code"
}

variable "network_mode" {
  description = "SANDBOX (no network), PUBLIC (internet) or VPC (private subnets)."
  type        = string
  default     = "SANDBOX"

  validation {
    condition     = contains(["SANDBOX", "PUBLIC", "VPC"], var.network_mode)
    error_message = "network_mode must be SANDBOX, PUBLIC or VPC."
  }
}

variable "subnet_ids" {
  description = "Private subnets (VPC mode only)."
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Security groups (VPC mode only)."
  type        = list(string)
  default     = []
}

variable "workspace_bucket_arn" {
  description = "Optional S3 bucket the sandbox can read/write for file hand-off. null = no S3 access."
  type        = string
  default     = null
}

variable "workspace_prefix" {
  description = "Prefix inside the workspace bucket the sandbox is limited to."
  type        = string
  default     = "code-interpreter/"
}

variable "kms_key_arn" {
  description = "KMS key protecting the workspace bucket."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
