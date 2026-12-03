aws_region  = "us-east-1"
project     = "aiplat"
environment = "dev"

force_destroy      = true
vpc_cidr           = "10.20.0.0/16"
az_count           = 2
single_nat_gateway = true

log_retention_days = 14
alarm_emails       = []

enable_knowledge_base    = true
enable_agentcore_memory  = true
enable_agentcore_gateway = true
enable_code_interpreter  = true

# Step 1: apply with image_tag unset -> creates the ECR repo.
# Step 2: build + push the ARM64 image (make agent-push AGENT=sample-agent),
#         set image_tag, apply again -> creates the AgentCore runtime.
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
