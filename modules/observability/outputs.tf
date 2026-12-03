output "alarm_topic_arn" {
  description = "SNS topic for platform alarms."
  value       = aws_sns_topic.alarms.arn
}

output "invocation_log_group_name" {
  description = "Bedrock model invocation log group (null if disabled)."
  value       = try(aws_cloudwatch_log_group.invocations[0].name, null)
}

output "dashboard_name" {
  description = "CloudWatch dashboard name."
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}
