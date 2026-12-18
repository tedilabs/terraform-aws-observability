output "region" {
  description = "The AWS region in which the alarm mute rule is created."
  value       = aws_cloudwatch_alarm_mute_rule.this.region
}

output "arn" {
  description = "The ARN of the CloudWatch alarm mute rule."
  value       = aws_cloudwatch_alarm_mute_rule.this.arn
}

output "name" {
  description = "The name for the CloudWatch alarm mute rule."
  value       = aws_cloudwatch_alarm_mute_rule.this.name
}

output "description" {
  description = "The description for the CloudWatch alarm mute rule."
  value       = aws_cloudwatch_alarm_mute_rule.this.description
}

output "type" {
  description = "The type of the CloudWatch alarm mute rule. Valid values are `ONE_TIME`, `RECURRING`."
  value       = aws_cloudwatch_alarm_mute_rule.this.mute_type
}

output "status" {
  description = "The current status of the CloudWatch alarm mute rule. Valid values are `SCHEDULED`, `ACTIVE`, `EXPIRED`."
  value       = aws_cloudwatch_alarm_mute_rule.this.status
}

output "schedule" {
  description = <<EOF
  The schedule for the CloudWatch alarm mute rule.
    `expression` - The schedule expression for the mute window.
    `duration` - The duration of each mute window in ISO 8601 format.
    `timezone` - The time zone used to evaluate the schedule expression.
    `start_date` - The date and time when the rule takes effect.
    `expire_date` - The date and time when the rule expires.
  EOF
  value = {
    expression  = aws_cloudwatch_alarm_mute_rule.this.rule[0].schedule[0].expression
    duration    = aws_cloudwatch_alarm_mute_rule.this.rule[0].schedule[0].duration
    timezone    = aws_cloudwatch_alarm_mute_rule.this.rule[0].schedule[0].timezone
    start_date  = aws_cloudwatch_alarm_mute_rule.this.start_date
    expire_date = aws_cloudwatch_alarm_mute_rule.this.expire_date
  }
}

output "alarm_names" {
  description = "The set of names of the CloudWatch alarms targeted by the alarm mute rule."
  value       = try(aws_cloudwatch_alarm_mute_rule.this.mute_targets[0].alarm_names, toset([]))
}

output "updated_at" {
  description = "The date and time when the CloudWatch alarm mute rule was last updated."
  value       = aws_cloudwatch_alarm_mute_rule.this.last_updated_timestamp
}
