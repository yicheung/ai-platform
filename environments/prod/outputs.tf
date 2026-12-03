output "platform" {
  description = "All platform outputs for this environment."
  value = {
    vpc_id              = module.platform.vpc_id
    buckets             = module.platform.buckets
    ecr_repository_urls = module.platform.ecr_repository_urls
    guardrail           = module.platform.guardrail
    knowledge_base      = module.platform.knowledge_base
    memory_id           = module.platform.memory_id
    gateway_url         = module.platform.gateway_url
    agent_runtimes      = module.platform.agent_runtimes
    dashboard_name      = module.platform.dashboard_name
  }
}
