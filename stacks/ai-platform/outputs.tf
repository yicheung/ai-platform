output "kms_key_arn" {
  description = "Platform KMS key ARN."
  value       = module.kms.key_arn
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.networking.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.networking.private_subnet_ids
}

output "buckets" {
  description = "Platform S3 buckets."
  value       = module.storage.bucket_ids
}

output "ecr_repository_urls" {
  description = "ECR repository per agent (push ARM64 images here)."
  value       = module.ecr.repository_urls
}

output "guardrail" {
  description = "Default guardrail ID and version."
  value = {
    id      = module.guardrail.guardrail_id
    version = module.guardrail.guardrail_version
  }
}

output "knowledge_base" {
  description = "Knowledge base and data source IDs."
  value = var.enable_knowledge_base ? {
    id             = module.knowledge_base[0].knowledge_base_id
    data_source_id = module.knowledge_base[0].data_source_id
  } : null
}

output "memory_id" {
  description = "AgentCore Memory ID."
  value       = try(module.memory[0].memory_id, null)
}

output "gateway_url" {
  description = "AgentCore Gateway MCP URL."
  value       = try(module.gateway[0].gateway_url, null)
}

output "code_interpreter_id" {
  description = "AgentCore Code Interpreter ID."
  value       = try(module.code_interpreter[0].code_interpreter_id, null)
}

output "agent_runtimes" {
  description = "Deployed agent runtimes."
  value = {
    for k, m in module.agent_runtime : k => {
      arn       = m.agent_runtime_arn
      version   = m.agent_runtime_version
      endpoints = m.endpoint_arns
    }
  }
}

output "alarm_topic_arn" {
  description = "SNS topic for alarms."
  value       = module.observability.alarm_topic_arn
}

output "dashboard_name" {
  description = "CloudWatch dashboard."
  value       = module.observability.dashboard_name
}
