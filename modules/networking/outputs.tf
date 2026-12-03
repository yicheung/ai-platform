output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR block."
  value       = module.vpc.vpc_cidr_block
}

output "private_subnet_ids" {
  description = "Private subnet IDs (agent workloads, endpoints)."
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Public subnet IDs (NAT only)."
  value       = module.vpc.public_subnets
}

output "agent_security_group_id" {
  description = "Security group for AgentCore runtimes in VPC mode."
  value       = aws_security_group.agents.id
}

output "endpoint_security_group_id" {
  description = "Security group attached to interface endpoints."
  value       = aws_security_group.endpoints.id
}
