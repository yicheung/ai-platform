output "knowledge_base_id" {
  description = "Knowledge base ID (pass to agents for Retrieve / RetrieveAndGenerate)."
  value       = aws_bedrockagent_knowledge_base.this.id
}

output "knowledge_base_arn" {
  description = "Knowledge base ARN."
  value       = aws_bedrockagent_knowledge_base.this.arn
}

output "data_source_id" {
  description = "S3 data source ID (used to start ingestion jobs)."
  value       = aws_bedrockagent_data_source.s3.data_source_id
}

output "vector_index_arn" {
  description = "S3 Vectors index ARN."
  value       = aws_s3vectors_index.this.index_arn
}
