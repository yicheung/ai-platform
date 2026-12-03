################################################################################
# AgentCore Gateway
# MCP endpoint that exposes tools (Lambda, OpenAPI, Smithy, MCP servers) to
# agents. Add aws_bedrockagentcore_gateway_target resources per tool.
################################################################################

data "aws_caller_identity" "current" {}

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
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_iam_role" "gateway" {
  name               = "${var.name}-gateway"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "gateway" {
  dynamic "statement" {
    for_each = length(var.lambda_target_arns) > 0 ? [var.lambda_target_arns] : []
    content {
      sid       = "InvokeLambdaTargets"
      actions   = ["lambda:InvokeFunction"]
      resources = statement.value
    }
  }

  statement {
    sid = "WorkloadIdentity"
    actions = [
      "bedrock-agentcore:GetWorkloadAccessToken",
      "bedrock-agentcore:GetResourceOauth2Token",
      "bedrock-agentcore:GetResourceApiKey",
    ]
    resources = ["*"]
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

resource "aws_iam_role_policy" "gateway" {
  name   = "gateway"
  role   = aws_iam_role.gateway.id
  policy = data.aws_iam_policy_document.gateway.json
}

resource "aws_bedrockagentcore_gateway" "this" {
  name        = var.name
  description = var.description
  role_arn    = aws_iam_role.gateway.arn
  kms_key_arn = var.kms_key_arn

  protocol_type   = "MCP"
  authorizer_type = var.jwt_authorizer == null ? "AWS_IAM" : "CUSTOM_JWT"

  dynamic "authorizer_configuration" {
    for_each = var.jwt_authorizer == null ? [] : [var.jwt_authorizer]
    content {
      custom_jwt_authorizer {
        discovery_url    = authorizer_configuration.value.discovery_url
        allowed_audience = authorizer_configuration.value.allowed_audience
        allowed_clients  = authorizer_configuration.value.allowed_clients
      }
    }
  }

  protocol_configuration {
    mcp {
      instructions = var.instructions
      search_type  = "SEMANTIC"
    }
  }

  tags = var.tags

  depends_on = [aws_iam_role_policy.gateway]
}
