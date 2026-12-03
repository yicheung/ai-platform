variable "name_prefix" {
  description = "Repository namespace (<prefix>/<agent>)."
  type        = string
}

variable "repositories" {
  description = "Agent names that need an image repository."
  type        = set(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key for image encryption."
  type        = string
}

variable "image_tag_mutability" {
  description = "MUTABLE or IMMUTABLE. IMMUTABLE is recommended so runtime versions map to exact images."
  type        = string
  default     = "IMMUTABLE"
}

variable "max_image_count" {
  description = "Number of images to retain per repository."
  type        = number
  default     = 30
}

variable "force_delete" {
  description = "Delete repositories even if they contain images (dev only)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
