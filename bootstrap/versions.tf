terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.25"
    }
  }

  # Bootstrap uses local state. After the first apply you can migrate it into
  # the bucket it created by adding an s3 backend block and running
  # `terraform init -migrate-state`.
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy  = "terraform"
      Repository = "ai-platform"
      Component  = "bootstrap"
    }
  }
}
