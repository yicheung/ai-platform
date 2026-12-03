variable "name" {
  description = "Name prefix for observability resources."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key for log groups and SNS."
  type        = string
}

variable "logs_bucket_name" {
  description = "S3 bucket for Bedrock invocation logs / large payloads."
  type        = string
}

variable "enable_model_invocation_logging" {
  description = "Enable Bedrock model invocation logging. This is an account+region singleton: enable it in only one stack per account/region."
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "CloudWatch log retention."
  type        = number
  default     = 30
}

variable "alarm_emails" {
  description = "Email addresses subscribed to the alarm topic."
  type        = list(string)
  default     = []
}

variable "throttle_alarm_threshold" {
  description = "Throttled invocations per 5 min that trigger an alarm."
  type        = number
  default     = 10
}

variable "server_error_alarm_threshold" {
  description = "5xx errors per 5 min that trigger an alarm."
  type        = number
  default     = 5
}

variable "latency_p90_alarm_ms" {
  description = "p90 invocation latency (ms) that triggers an alarm."
  type        = number
  default     = 20000
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
