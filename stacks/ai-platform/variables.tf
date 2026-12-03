################################################################################
# General
################################################################################

variable "project" {
  description = "Short project name used in resource names (keep it short: bucket names are length-limited)."
  type        = string
  default     = "aiplat"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)."
  type        = string
}

variable "tags" {
  description = "Extra tags applied to all resources."
  type        = map(string)
  default     = {}
}

variable "force_destroy" {
  description = "Allow destroying non-empty buckets / repos. Only true in dev."
  type        = bool
  default     = false
}

variable "kms_deletion_window_in_days" {
  description = "KMS key deletion waiting period."
  type        = number
  default     = 30
}

variable "log_retention_days" {
  description = "CloudWatch log retention."
  type        = number
  default     = 30
}

################################################################################
# Networking
################################################################################

variable "vpc_cidr" {
  description = "VPC CIDR (/16)."
  type        = string
  default     = "10.20.0.0/16"
}

variable "az_count" {
  description = "AZs to use (2-3)."
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Create NAT gateway(s)."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway (false in prod for AZ resilience)."
  type        = bool
  default     = true
}

################################################################################
# Models
################################################################################

variable "default_model_id" {
  description = "Default model / inference profile ID passed to agents as MODEL_ID."
  type        = string
  default     = "us.anthropic.claude-sonnet-4-5-20250929-v1:0"
}

variable "allowed_model_ids" {
  description = "Foundation model ID patterns agents may invoke (wildcards allowed)."
  type        = list(string)
  default     = ["anthropic.claude-*", "amazon.nova-*", "amazon.titan-embed-*"]
}

variable "allowed_inference_profile_ids" {
  description = "Inference profile ID patterns agents may invoke (cross-region profiles)."
  type        = list(string)
  default     = ["us.anthropic.claude-*", "global.anthropic.claude-*", "us.amazon.nova-*"]
}

################################################################################
# Bedrock
################################################################################

variable "guardrail_denied_topics" {
  description = "Denied topics for the default guardrail."
  type = map(object({
    definition = string
    examples   = list(string)
  }))
  default = {}
}

variable "enable_knowledge_base" {
  description = "Create the Bedrock Knowledge Base (S3 Vectors)."
  type        = bool
  default     = true
}

variable "knowledge_base_inclusion_prefix" {
  description = "S3 prefix in the knowledge-base bucket to ingest."
  type        = string
  default     = null
}

variable "embedding_model_id" {
  description = "Embedding model for the knowledge base."
  type        = string
  default     = "amazon.titan-embed-text-v2:0"
}

variable "embedding_dimensions" {
  description = "Embedding dimensions."
  type        = number
  default     = 1024
}

variable "enable_model_invocation_logging" {
  description = "Enable Bedrock model invocation logging (account+region singleton)."
  type        = bool
  default     = true
}

variable "alarm_emails" {
  description = "Emails subscribed to platform alarms."
  type        = list(string)
  default     = []
}

################################################################################
# AgentCore
################################################################################

variable "enable_agentcore_memory" {
  description = "Create shared AgentCore Memory."
  type        = bool
  default     = true
}

variable "memory_event_expiry_days" {
  description = "Short-term memory event expiry (7-365 days)."
  type        = number
  default     = 30
}

variable "enable_agentcore_gateway" {
  description = "Create the AgentCore MCP Gateway."
  type        = bool
  default     = true
}

variable "gateway_jwt_authorizer" {
  description = "Inbound OAuth for the gateway (null = IAM auth)."
  type = object({
    discovery_url    = string
    allowed_audience = optional(list(string))
    allowed_clients  = optional(list(string))
  })
  default = null
}

variable "gateway_lambda_target_arns" {
  description = "Lambda functions exposed as gateway tools."
  type        = list(string)
  default     = []
}

variable "enable_code_interpreter" {
  description = "Create an AgentCore Code Interpreter (sandbox for agent-generated code)."
  type        = bool
  default     = true
}

variable "code_interpreter_network_mode" {
  description = "SANDBOX (no network, default), PUBLIC or VPC."
  type        = string
  default     = "SANDBOX"
}

variable "agent_jwt_authorizer" {
  description = "Inbound OAuth for agent runtimes (null = IAM auth)."
  type = object({
    discovery_url    = string
    allowed_audience = optional(list(string))
    allowed_clients  = optional(list(string))
  })
  default = null
}

variable "agents" {
  description = <<-EOT
    Agents hosted on AgentCore Runtime. An ECR repo is always created; the
    runtime is only created once image_tag is set (build + push first).
  EOT
  type = map(object({
    description           = optional(string)
    image_tag             = optional(string)
    server_protocol       = optional(string, "HTTP")
    network_mode          = optional(string, "VPC")
    endpoints             = optional(list(string), ["live"])
    environment_variables = optional(map(string), {})
  }))
  default = {}
}
