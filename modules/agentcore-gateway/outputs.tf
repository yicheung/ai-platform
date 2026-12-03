output "gateway_id" {
  description = "Gateway ID."
  value       = aws_bedrockagentcore_gateway.this.gateway_id
}

output "gateway_arn" {
  description = "Gateway ARN."
  value       = aws_bedrockagentcore_gateway.this.gateway_arn
}

output "gateway_url" {
  description = "MCP endpoint URL for agents."
  value       = aws_bedrockagentcore_gateway.this.gateway_url
}

output "role_arn" {
  description = "Gateway service role ARN."
  value       = aws_iam_role.gateway.arn
}
