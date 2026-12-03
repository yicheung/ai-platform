variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
}

variable "project" {
  description = "Project short name."
  type        = string
  default     = "aiplat"
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "tags" {
  description = "Extra tags."
  type        = map(string)
  default     = {}
}

variable "force_destroy" {
  description = "Allow destroying non-empty buckets / repos."
  type        = bool
  default     = false
}

variable "vpc_cidr" {
  description = "VPC CIDR."
  type        = string
}

variable "az_count" {
  description = "Number of AZs."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Share one NAT gateway across AZs."
  type        = bool
  default     = true
}

variable "default_model_id" {
  description = "Default model / inference profile for agents."
  type        = string
  default     = "us.anthropic.claude-sonnet-4-5-20250929-v1:0"
}

variable "enable_knowledge_base" {
  description = "Create the Bedrock Knowledge Base."
  type        = bool
  default     = true
}

variable "enable_model_invocation_logging" {
  description = "Enable Bedrock model invocation logging (one stack per account/region)."
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Log retention in days."
  type        = number
  default     = 30
}

variable "alarm_emails" {
  description = "Alarm email subscribers."
  type        = list(string)
  default     = []
}

variable "enable_agentcore_memory" {
  description = "Create AgentCore Memory."
  type        = bool
  default     = true
}

variable "enable_agentcore_gateway" {
  description = "Create AgentCore Gateway."
  type        = bool
  default     = true
}

variable "enable_code_interpreter" {
  description = "Create AgentCore Code Interpreter."
  type        = bool
  default     = true
}

variable "agents" {
  description = "Agents to host on AgentCore Runtime (see stacks/ai-platform/variables.tf)."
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
