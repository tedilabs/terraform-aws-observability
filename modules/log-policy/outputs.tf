output "region" {
  description = "The AWS region in which the CloudWatch Logs resource policy is created."
  value       = aws_cloudwatch_log_resource_policy.this.region
}

output "scope" {
  description = "The scope of the CloudWatch Logs resource policy (`ACCOUNT` or `RESOURCE`)."
  value       = aws_cloudwatch_log_resource_policy.this.policy_scope
}

output "name" {
  description = "The policy name for `ACCOUNT` scope or the log group name for `RESOURCE` scope."
  value       = var.scope == "RESOURCE" ? var.name : aws_cloudwatch_log_resource_policy.this.policy_name
}

output "revision_id" {
  description = "The revision ID of the log group's resource policy, or `null` for `ACCOUNT` scope."
  value       = var.scope == "RESOURCE" ? aws_cloudwatch_log_resource_policy.this.revision_id : null
}

output "service" {
  description = "The identity of the AWS service principal which is allowed to deliver logs to this account."
  value       = var.service
}

output "statements" {
  description = "The effective log groups and source conditions for each policy statement, keyed by statement ID."
  value = {
    for statement in local.statements :
    statement.sid => {
      log_groups = statement.log_groups

      account_whitelist  = try(statement.account_whitelist, null)
      resource_whitelist = try(statement.resource_whitelist, null)
    }
  }
}
