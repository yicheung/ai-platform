################################################################################
# AI Platform stack
# Composes the platform modules for a single environment. Each environment
# root (environments/<env>) calls this stack with its own tfvars.
################################################################################

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  name_prefix = "${var.project}-${var.environment}"
  account_id  = data.aws_caller_identity.current.account_id
  partition   = data.aws_partition.current.partition

  tags = merge(var.tags, {
    Project     = var.project
    Environment = var.environment
  })

  allowed_model_arns = concat(
    [for m in var.allowed_model_ids : "arn:${local.partition}:bedrock:*::foundation-model/${m}"],
    [for p in var.allowed_inference_profile_ids : "arn:${local.partition}:bedrock:*:${local.account_id}:inference-profile/${p}"],
  )

  # Agents only get a runtime once an image tag is set (push image first).
  deployable_agents = { for k, a in var.agents : k => a if a.image_tag != null }
}

################################################################################
# Foundation
################################################################################

module "kms" {
  source = "../../modules/kms"

  name                    = local.name_prefix
  deletion_window_in_days = var.kms_deletion_window_in_days
  tags                    = local.tags
}

module "networking" {
  source = "../../modules/networking"

  name               = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway
  kms_key_arn        = module.kms.key_arn
  log_retention_days = var.log_retention_days
  tags               = local.tags
}

module "storage" {
  source = "../../modules/storage"

  name_prefix   = local.name_prefix
  kms_key_arn   = module.kms.key_arn
  force_destroy = var.force_destroy
  tags          = local.tags
}

module "ecr" {
  source = "../../modules/ecr"

  name_prefix  = local.name_prefix
  repositories = toset(keys(var.agents))
  kms_key_arn  = module.kms.key_arn
  force_delete = var.force_destroy
  tags         = local.tags
}

module "observability" {
  source = "../../modules/observability"

  name                            = local.name_prefix
  kms_key_arn                     = module.kms.key_arn
  logs_bucket_name                = module.storage.bucket_ids["logs"]
  enable_model_invocation_logging = var.enable_model_invocation_logging
  log_retention_days              = var.log_retention_days
  alarm_emails                    = var.alarm_emails
  tags                            = local.tags
}

################################################################################
# Bedrock
################################################################################

module "guardrail" {
  source = "../../modules/bedrock-guardrail"

  name          = "${local.name_prefix}-default"
  kms_key_arn   = module.kms.key_arn
  denied_topics = var.guardrail_denied_topics
  tags          = local.tags
}

module "knowledge_base" {
  source = "../../modules/bedrock-knowledge-base"
  count  = var.enable_knowledge_base ? 1 : 0

  name                 = "${local.name_prefix}-kb"
  source_bucket_arn    = module.storage.bucket_arns["knowledge-base"]
  inclusion_prefix     = var.knowledge_base_inclusion_prefix
  embedding_model_id   = var.embedding_model_id
  embedding_dimensions = var.embedding_dimensions
  kms_key_arn          = module.kms.key_arn
  force_destroy        = var.force_destroy
  tags                 = local.tags
}

################################################################################
# AgentCore
################################################################################

module "memory" {
  source = "../../modules/agentcore-memory"
  count  = var.enable_agentcore_memory ? 1 : 0

  name_prefix       = local.name_prefix
  name              = "${local.name_prefix}-memory"
  event_expiry_days = var.memory_event_expiry_days
  kms_key_arn       = module.kms.key_arn
  tags              = local.tags
}

module "gateway" {
  source = "../../modules/agentcore-gateway"
  count  = var.enable_agentcore_gateway ? 1 : 0

  name               = "${local.name_prefix}-tools"
  jwt_authorizer     = var.gateway_jwt_authorizer
  lambda_target_arns = var.gateway_lambda_target_arns
  kms_key_arn        = module.kms.key_arn
  tags               = local.tags
}

module "code_interpreter" {
  source = "../../modules/agentcore-code-interpreter"
  count  = var.enable_code_interpreter ? 1 : 0

  name                 = "${local.name_prefix}-sandbox"
  network_mode         = var.code_interpreter_network_mode
  subnet_ids           = module.networking.private_subnet_ids
  security_group_ids   = [module.networking.agent_security_group_id]
  workspace_bucket_arn = module.storage.bucket_arns["agent-artifacts"]
  kms_key_arn          = module.kms.key_arn
  tags                 = local.tags
}

module "agent_runtime" {
  source   = "../../modules/agentcore-runtime"
  for_each = local.deployable_agents

  name_prefix        = local.name_prefix
  agent_name         = each.key
  description        = each.value.description
  container_uri      = "${module.ecr.repository_urls[each.key]}:${each.value.image_tag}"
  ecr_repository_arn = module.ecr.repository_arns[each.key]
  server_protocol    = each.value.server_protocol
  network_mode       = each.value.network_mode
  subnet_ids         = module.networking.private_subnet_ids
  security_group_ids = [module.networking.agent_security_group_id]
  endpoints          = each.value.endpoints
  jwt_authorizer     = var.agent_jwt_authorizer

  allowed_model_arns   = local.allowed_model_arns
  guardrail_arn        = module.guardrail.guardrail_arn
  knowledge_base_arn   = try(module.knowledge_base[0].knowledge_base_arn, null)
  memory_arn           = try(module.memory[0].memory_arn, null)
  gateway_arn          = try(module.gateway[0].gateway_arn, null)
  code_interpreter_arn = try(module.code_interpreter[0].code_interpreter_arn, null)
  kms_key_arn          = module.kms.key_arn

  environment_variables = merge(
    {
      PLATFORM_ENV      = var.environment
      MODEL_ID          = var.default_model_id
      GUARDRAIL_ID      = module.guardrail.guardrail_id
      GUARDRAIL_VERSION = module.guardrail.guardrail_version
    },
    var.enable_knowledge_base ? { KNOWLEDGE_BASE_ID = module.knowledge_base[0].knowledge_base_id } : {},
    var.enable_agentcore_memory ? { MEMORY_ID = module.memory[0].memory_id } : {},
    var.enable_agentcore_gateway ? { GATEWAY_URL = module.gateway[0].gateway_url } : {},
    var.enable_code_interpreter ? { CODE_INTERPRETER_ID = module.code_interpreter[0].code_interpreter_id } : {},
    each.value.environment_variables,
  )

  tags = merge(local.tags, { Agent = each.key })
}
