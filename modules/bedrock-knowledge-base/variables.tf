variable "name" {
  description = "Knowledge base name (also used for vector bucket / index / role names)."
  type        = string
}

variable "description" {
  description = "Knowledge base description."
  type        = string
  default     = "Platform knowledge base"
}

variable "source_bucket_arn" {
  description = "S3 bucket ARN holding source documents."
  type        = string
}

variable "inclusion_prefix" {
  description = "Optional S3 prefix to restrict ingestion to (e.g. \"docs/\")."
  type        = string
  default     = null
}

variable "embedding_model_id" {
  description = "Bedrock embedding model ID."
  type        = string
  default     = "amazon.titan-embed-text-v2:0"
}

variable "embedding_dimensions" {
  description = "Embedding vector dimensions (Titan v2 supports 256, 512, 1024)."
  type        = number
  default     = 1024
}

variable "chunk_max_tokens" {
  description = "Max tokens per chunk."
  type        = number
  default     = 512
}

variable "chunk_overlap_percentage" {
  description = "Overlap between chunks (1-99)."
  type        = number
  default     = 20
}

variable "kms_key_arn" {
  description = "KMS key for vector bucket and data source encryption."
  type        = string
}

variable "force_destroy" {
  description = "Allow destroying the vector bucket with data in it (dev only)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
