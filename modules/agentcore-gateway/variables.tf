variable "name" {
  description = "Gateway name (letters, digits, hyphens)."
  type        = string
}

variable "description" {
  description = "Gateway description."
  type        = string
  default     = "Platform MCP tool gateway"
}

variable "instructions" {
  description = "Instructions surfaced to MCP clients."
  type        = string
  default     = "Platform tool gateway. Use semantic search to discover tools."
}

variable "jwt_authorizer" {
  description = "Inbound OAuth (e.g. Cognito / Okta / Entra). null = AWS_IAM (SigV4) auth."
  type = object({
    discovery_url    = string
    allowed_audience = optional(list(string))
    allowed_clients  = optional(list(string))
  })
  default = null
}

variable "lambda_target_arns" {
  description = "Lambda functions the gateway may invoke as tool targets."
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key for gateway encryption."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
