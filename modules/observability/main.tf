################################################################################
# Observability
# - Bedrock model invocation logging (CloudWatch + S3 for large payloads)
# - SNS alarm topic + alarms on throttling / server errors / latency
# - CloudWatch dashboard for model usage and AgentCore runtimes
#
# NOTE: AgentCore traces/spans land in CloudWatch GenAI Observability once
# CloudWatch Transaction Search is enabled (one-time, per account/region).
################################################################################

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region
  partition  = data.aws_partition.current.partition
}

################################################################################
# Model invocation logging (account + region singleton)
################################################################################

resource "aws_cloudwatch_log_group" "invocations" {
  count = var.enable_model_invocation_logging ? 1 : 0

  name              = "/aws/bedrock/${var.name}/model-invocations"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
  tags              = var.tags
}

data "aws_iam_policy_document" "bedrock_logging_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:${local.partition}:bedrock:${local.region}:${local.account_id}:*"]
    }
  }
}

resource "aws_iam_role" "bedrock_logging" {
  count = var.enable_model_invocation_logging ? 1 : 0

  name               = "${var.name}-bedrock-logging"
  assume_role_policy = data.aws_iam_policy_document.bedrock_logging_assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "bedrock_logging" {
  count = var.enable_model_invocation_logging ? 1 : 0

  statement {
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.invocations[0].arn}:log-stream:*"]
  }
}

resource "aws_iam_role_policy" "bedrock_logging" {
  count = var.enable_model_invocation_logging ? 1 : 0

  name   = "bedrock-invocation-logging"
  role   = aws_iam_role.bedrock_logging[0].id
  policy = data.aws_iam_policy_document.bedrock_logging[0].json
}

resource "aws_bedrock_model_invocation_logging_configuration" "this" {
  count = var.enable_model_invocation_logging ? 1 : 0

  logging_config {
    text_data_delivery_enabled      = true
    image_data_delivery_enabled     = true
    embedding_data_delivery_enabled = false

    cloudwatch_config {
      log_group_name = aws_cloudwatch_log_group.invocations[0].name
      role_arn       = aws_iam_role.bedrock_logging[0].arn

      large_data_delivery_s3_config {
        bucket_name = var.logs_bucket_name
        key_prefix  = "bedrock/large-data"
      }
    }

    s3_config {
      bucket_name = var.logs_bucket_name
      key_prefix  = "bedrock/invocations"
    }
  }

  depends_on = [aws_iam_role_policy.bedrock_logging]
}

################################################################################
# Alarms
################################################################################

resource "aws_sns_topic" "alarms" {
  name              = "${var.name}-alarms"
  kms_master_key_id = var.kms_key_arn
  tags              = var.tags
}

resource "aws_sns_topic_subscription" "email" {
  for_each = toset(var.alarm_emails)

  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_cloudwatch_metric_alarm" "bedrock_throttles" {
  alarm_name          = "${var.name}-bedrock-throttles"
  alarm_description   = "Bedrock invocations are being throttled - check service quotas / provisioned throughput."
  namespace           = "AWS/Bedrock"
  metric_name         = "InvocationThrottles"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 2
  threshold           = var.throttle_alarm_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  tags                = var.tags
}

resource "aws_cloudwatch_metric_alarm" "bedrock_server_errors" {
  alarm_name          = "${var.name}-bedrock-server-errors"
  alarm_description   = "Bedrock returned 5xx errors."
  namespace           = "AWS/Bedrock"
  metric_name         = "InvocationServerErrors"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = var.server_error_alarm_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  tags                = var.tags
}

resource "aws_cloudwatch_metric_alarm" "bedrock_latency_p90" {
  alarm_name          = "${var.name}-bedrock-latency-p90"
  alarm_description   = "Bedrock p90 invocation latency is above threshold."
  namespace           = "AWS/Bedrock"
  metric_name         = "InvocationLatency"
  extended_statistic  = "p90"
  period              = 300
  evaluation_periods  = 3
  threshold           = var.latency_p90_alarm_ms
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  tags                = var.tags
}

################################################################################
# Dashboard
################################################################################

resource "aws_cloudwatch_dashboard" "this" {
  dashboard_name = "${var.name}-ai-platform"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "Bedrock invocations / errors"
          region  = local.region
          stat    = "Sum"
          period  = 300
          metrics = [
            ["AWS/Bedrock", "Invocations"],
            [".", "InvocationClientErrors"],
            [".", "InvocationServerErrors"],
            [".", "InvocationThrottles"],
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "Bedrock tokens"
          region  = local.region
          stat    = "Sum"
          period  = 300
          metrics = [
            ["AWS/Bedrock", "InputTokenCount"],
            [".", "OutputTokenCount"],
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "Bedrock latency (p50 / p90 / p99)"
          region  = local.region
          period  = 300
          metrics = [
            ["AWS/Bedrock", "InvocationLatency", { stat = "p50" }],
            ["...", { stat = "p90" }],
            ["...", { stat = "p99" }],
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "AgentCore runtime invocations / errors"
          region  = local.region
          stat    = "Sum"
          period  = 300
          metrics = [
            ["AWS/Bedrock-AgentCore", "Invocations"],
            [".", "SystemErrors"],
            [".", "UserErrors"],
            [".", "Throttles"],
          ]
        }
      },
    ]
  })
}
