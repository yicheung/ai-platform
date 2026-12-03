variable "name_prefix" {
  description = "Prefix for IAM resources."
  type        = string
}

variable "name" {
  description = "Memory name. Hyphens are converted to underscores."
  type        = string
}

variable "description" {
  description = "Memory description."
  type        = string
  default     = "Shared agent memory"
}

variable "event_expiry_days" {
  description = "Days until short-term memory events expire (7-365)."
  type        = number
  default     = 30

  validation {
    condition     = var.event_expiry_days >= 7 && var.event_expiry_days <= 365
    error_message = "event_expiry_days must be between 7 and 365."
  }
}

variable "strategies" {
  description = "Long-term memory strategies. type: SEMANTIC | SUMMARIZATION | USER_PREFERENCE | EPISODIC."
  type = map(object({
    type                = string
    description         = optional(string)
    namespace_templates = list(string)
  }))
  default = {
    semantic_facts = {
      type                = "SEMANTIC"
      description         = "Facts extracted from conversations"
      namespace_templates = ["/facts/{actorId}"]
    }
    user_preferences = {
      type                = "USER_PREFERENCE"
      description         = "Per-user preferences"
      namespace_templates = ["/preferences/{actorId}"]
    }
    session_summaries = {
      type                = "SUMMARIZATION"
      description         = "Per-session summaries"
      namespace_templates = ["/summaries/{actorId}/{sessionId}"]
    }
  }
}

variable "kms_key_arn" {
  description = "KMS key for memory encryption."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
