aws_region  = "us-east-1"
project     = "aiplat"
environment = "prod"

force_destroy      = false
vpc_cidr           = "10.40.0.0/16"
az_count           = 3
single_nat_gateway = false # one NAT per AZ for resilience

log_retention_days = 90
alarm_emails       = [] # e.g. ["ai-platform-oncall@example.com"]

# Model invocation logging is one config per account+region.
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
