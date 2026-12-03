################################################################################
# AgentCore Memory
# Short-term (events) + long-term memory strategies shared by agents.
################################################################################

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock-agentcore.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "memory" {
  name               = "${var.name_prefix}-agentcore-memory"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "memory_inference" {
  role       = aws_iam_role.memory.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonBedrockAgentCoreMemoryBedrockModelInferenceExecutionRolePolicy"
}

resource "aws_bedrockagentcore_memory" "this" {
  # Name must match ^[a-zA-Z][a-zA-Z0-9_]{0,47}$
  name                      = replace(var.name, "-", "_")
  description               = var.description
  event_expiry_duration     = var.event_expiry_days
  encryption_key_arn        = var.kms_key_arn
  memory_execution_role_arn = aws_iam_role.memory.arn
  tags                      = var.tags

  depends_on = [aws_iam_role_policy_attachment.memory_inference]
}

resource "aws_bedrockagentcore_memory_strategy" "this" {
  for_each = var.strategies

  memory_id           = aws_bedrockagentcore_memory.this.id
  name                = replace(each.key, "-", "_")
  type                = each.value.type
  description         = each.value.description
  namespace_templates = each.value.namespace_templates
}
