variable "name_prefix" {
  description = "Platform name prefix (e.g. aiplat-dev)."
  type        = string
}

variable "agent_name" {
  description = "Agent name (short, lowercase, hyphens ok)."
  type        = string
}

variable "description" {
  description = "Agent description."
  type        = string
  default     = null
}

variable "container_uri" {
  description = "Full ECR image URI incl. tag (ARM64 image)."
  type        = string
}

variable "ecr_repository_arn" {
  description = "ECR repository the runtime pulls from."
  type        = string
}

variable "server_protocol" {
  description = "HTTP (agent invocations), MCP (MCP server) or A2A."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "MCP", "A2A"], var.server_protocol)
    error_message = "server_protocol must be HTTP, MCP or A2A."
  }
}

variable "network_mode" {
  description = "PUBLIC or VPC."
  type        = string
  default     = "PUBLIC"

  validation {
    condition     = contains(["PUBLIC", "VPC"], var.network_mode)
    error_message = "network_mode must be PUBLIC or VPC."
  }
}

variable "subnet_ids" {
  description = "Private subnet IDs (VPC mode)."
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Security groups (VPC mode)."
  type        = list(string)
  default     = []
}

variable "environment_variables" {
  description = "Environment variables injected into the agent container."
  type        = map(string)
  default     = {}
}

variable "allowed_model_arns" {
  description = "Foundation model / inference profile ARNs the agent may invoke."
  type        = list(string)
}

variable "guardrail_arn" {
  description = "Guardrail the agent may apply."
  type        = string
  default     = null
}

variable "knowledge_base_arn" {
  description = "Knowledge base the agent may query."
  type        = string
  default     = null
}

variable "memory_arn" {
  description = "AgentCore Memory the agent may read/write."
  type        = string
  default     = null
}

variable "gateway_arn" {
  description = "AgentCore Gateway the agent may call."
  type        = string
  default     = null
}

variable "code_interpreter_arn" {
  description = "AgentCore Code Interpreter the agent may start sessions on."
  type        = string
  default     = null
}

variable "kms_key_arn" {
  description = "KMS key used by platform resources."
  type        = string
  default     = null
}

variable "jwt_authorizer" {
  description = "Inbound OAuth authorizer. null = IAM (SigV4) invocation only."
  type = object({
    discovery_url    = string
    allowed_audience = optional(list(string))
    allowed_clients  = optional(list(string))
  })
  default = null
}

variable "idle_session_timeout_seconds" {
  description = "Idle time before a session's microVM is stopped."
  type        = number
  default     = 900
}

variable "max_lifetime_seconds" {
  description = "Max lifetime of a session (up to 8h)."
  type        = number
  default     = 28800
}

variable "endpoints" {
  description = "Named endpoints pointing at the current runtime version (DEFAULT is created automatically)."
  type        = list(string)
  default     = ["live"]
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
