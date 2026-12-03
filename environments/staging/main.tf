module "platform" {
  source = "../../stacks/ai-platform"

  project       = var.project
  environment   = var.environment
  tags          = var.tags
  force_destroy = var.force_destroy

  # Networking
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway

  # Models
  default_model_id = var.default_model_id

  # Bedrock
  enable_knowledge_base           = var.enable_knowledge_base
  enable_model_invocation_logging = var.enable_model_invocation_logging
  log_retention_days              = var.log_retention_days
  alarm_emails                    = var.alarm_emails

  # AgentCore
  enable_agentcore_memory  = var.enable_agentcore_memory
  enable_agentcore_gateway = var.enable_agentcore_gateway
  enable_code_interpreter  = var.enable_code_interpreter
  agents                   = var.agents
}
