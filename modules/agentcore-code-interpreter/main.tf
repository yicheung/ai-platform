################################################################################
# AgentCore Code Interpreter
# Managed sandbox where agents run generated code (Python / JS / TS). Each
# session gets its own microVM that is destroyed and wiped when it ends.
#
# network_mode:
#   SANDBOX - no network access (default, safest for untrusted code)
#   PUBLIC  - internet access (e.g. pip install, public APIs)
#   VPC     - runs in your private subnets
################################################################################

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region
  partition  = data.aws_partition.current.partition

  # Same naming rule as other AgentCore resources: ^[a-zA-Z][a-zA-Z0-9_]{0,47}$
  interpreter_name = substr(replace(var.name, "-", "_"), 0, 48)
}

################################################################################
# Execution role (what code inside the sandbox can reach)
################################################################################

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock-agentcore.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:${local.partition}:bedrock-agentcore:${local.region}:${local.account_id}:*"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name}-code-interpreter"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "this" {
  statement {
    sid = "Logs"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["arn:${local.partition}:logs:${local.region}:${local.account_id}:log-group:/aws/bedrock-agentcore/*"]
  }

  # Optional scratch space in S3 so generated files (charts, CSVs) can be
  # handed back to the agent or user.
  dynamic "statement" {
    for_each = var.workspace_bucket_arn == null ? [] : [1]
    content {
      sid       = "WorkspaceList"
      actions   = ["s3:ListBucket"]
      resources = [var.workspace_bucket_arn]

      condition {
        test     = "StringLike"
        variable = "s3:prefix"
        values   = ["${var.workspace_prefix}*"]
      }
    }
  }

  dynamic "statement" {
    for_each = var.workspace_bucket_arn == null ? [] : [1]
    content {
      sid       = "WorkspaceObjects"
      actions   = ["s3:GetObject", "s3:PutObject"]
      resources = ["${var.workspace_bucket_arn}/${var.workspace_prefix}*"]
    }
  }

  dynamic "statement" {
    for_each = var.kms_key_arn == null ? [] : [var.kms_key_arn]
    content {
      sid       = "Kms"
      actions   = ["kms:Decrypt", "kms:GenerateDataKey"]
      resources = [statement.value]
    }
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "code-interpreter"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.this.json
}

################################################################################
# Code interpreter
################################################################################

resource "aws_bedrockagentcore_code_interpreter" "this" {
  name               = local.interpreter_name
  description        = var.description
  execution_role_arn = aws_iam_role.this.arn

  network_configuration {
    network_mode = var.network_mode

    dynamic "vpc_config" {
      for_each = var.network_mode == "VPC" ? [1] : []
      content {
        subnets         = var.subnet_ids
        security_groups = var.security_group_ids
      }
    }
  }

  tags = var.tags

  depends_on = [aws_iam_role_policy.this]
}
