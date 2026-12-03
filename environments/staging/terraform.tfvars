aws_region  = "us-east-1"
project     = "aiplat"
environment = "staging"

force_destroy      = false
vpc_cidr           = "10.30.0.0/16"
az_count           = 2
single_nat_gateway = true

log_retention_days = 30
alarm_emails       = []

# Model invocation logging is one config per account+region.
# If staging shares an account/region with dev, set this to false.
enable_model_invocation_logging = true

enable_knowledge_base    = true
enable_agentcore_memory  = true
enable_agentcore_gateway = true
enable_code_interpreter  = true

agents = {
  sample-agent = {
    description = "Sample Strands agent on AgentCore Runtime"
    # image_tag = "0.1.0"
    network_mode = "VPC"
  }
}

tags = {
  Owner      = "platform-team"
  CostCenter = "ai-platform"
}
