provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy   = "terraform"
      Repository  = "ai-platform"
      Environment = var.environment
    }
  }
}
