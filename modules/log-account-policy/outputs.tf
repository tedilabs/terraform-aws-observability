output "region" {
  description = "The AWS region in which the account policy is created."
  value       = aws_cloudwatch_log_account_policy.this.region
}

output "id" {
  description = "The ID of the CloudWatch Logs account policy."
  value       = aws_cloudwatch_log_account_policy.this.id
}

output "name" {
  description = "The name of the CloudWatch Logs account policy."
  value       = aws_cloudwatch_log_account_policy.this.policy_name
}

output "type" {
  description = "The type of the CloudWatch Logs account policy."
  value       = aws_cloudwatch_log_account_policy.this.policy_type
}

output "scope" {
  description = "The scope of the CloudWatch Logs account policy."
  value       = aws_cloudwatch_log_account_policy.this.scope
}

output "selection_criteria" {
  description = "The expression that specifies the log groups or data sources to which the account policy applies."
  value       = aws_cloudwatch_log_account_policy.this.selection_criteria
}
