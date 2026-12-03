output "code_interpreter_id" {
  description = "Code interpreter ID (pass to agents as CODE_INTERPRETER_ID)."
  value       = aws_bedrockagentcore_code_interpreter.this.code_interpreter_id
}

output "code_interpreter_arn" {
  description = "Code interpreter ARN (grant agents access to this)."
  value       = aws_bedrockagentcore_code_interpreter.this.code_interpreter_arn
}

output "execution_role_arn" {
  description = "Role assumed by code running inside the sandbox."
  value       = aws_iam_role.this.arn
}
