variable "name" {
  description = "Guardrail name."
  type        = string
}

variable "description" {
  description = "Guardrail description."
  type        = string
  default     = "Platform default guardrail"
}

variable "version_description" {
  description = "Description for the published guardrail version. Change it to publish a new version."
  type        = string
  default     = "v1"
}

variable "blocked_input_messaging" {
  description = "Message returned when input is blocked."
  type        = string
  default     = "Sorry, I can't help with that request."
}

variable "blocked_outputs_messaging" {
  description = "Message returned when output is blocked."
  type        = string
  default     = "Sorry, I can't provide that response."
}

variable "kms_key_arn" {
  description = "KMS key for guardrail encryption."
  type        = string
  default     = null
}

variable "content_filters" {
  description = "Content filter type => strengths (NONE|LOW|MEDIUM|HIGH). PROMPT_ATTACK output must be NONE."
  type = map(object({
    input_strength  = string
    output_strength = string
  }))
  default = {
    SEXUAL        = { input_strength = "HIGH", output_strength = "HIGH" }
    VIOLENCE      = { input_strength = "HIGH", output_strength = "HIGH" }
    HATE          = { input_strength = "HIGH", output_strength = "HIGH" }
    INSULTS       = { input_strength = "HIGH", output_strength = "HIGH" }
    MISCONDUCT    = { input_strength = "HIGH", output_strength = "HIGH" }
    PROMPT_ATTACK = { input_strength = "HIGH", output_strength = "NONE" }
  }
}

variable "pii_entities" {
  description = "PII entity type => action (BLOCK|ANONYMIZE)."
  type        = map(string)
  default = {
    EMAIL                     = "ANONYMIZE"
    PHONE                     = "ANONYMIZE"
    US_SOCIAL_SECURITY_NUMBER = "BLOCK"
    CREDIT_DEBIT_CARD_NUMBER  = "BLOCK"
    AWS_ACCESS_KEY            = "BLOCK"
    AWS_SECRET_KEY            = "BLOCK"
  }
}

variable "denied_topics" {
  description = "Denied topics: name => { definition, examples }."
  type = map(object({
    definition = string
    examples   = list(string)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
