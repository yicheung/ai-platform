output "agent_runtime_id" {
  description = "Agent runtime ID."
  value       = aws_bedrockagentcore_agent_runtime.this.agent_runtime_id
}

output "agent_runtime_arn" {
  description = "Agent runtime ARN (used with InvokeAgentRuntime)."
  value       = aws_bedrockagentcore_agent_runtime.this.agent_runtime_arn
}

output "agent_runtime_version" {
  description = "Current runtime version."
  value       = aws_bedrockagentcore_agent_runtime.this.agent_runtime_version
}

output "endpoint_arns" {
  description = "Map of endpoint name => endpoint ARN."
  value       = { for k, e in aws_bedrockagentcore_agent_runtime_endpoint.this : k => e.agent_runtime_endpoint_arn }
}

output "execution_role_arn" {
  description = "Runtime execution role ARN."
  value       = aws_iam_role.runtime.arn
}
