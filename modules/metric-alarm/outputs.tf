output "region" {
  description = "The AWS region in which the metric alarm is created."
  value       = aws_cloudwatch_metric_alarm.this.region
}

output "arn" {
  description = "The ARN of the CloudWatch metric alarm."
  value       = aws_cloudwatch_metric_alarm.this.arn
}

output "id" {
  description = "The ID of the CloudWatch metric alarm, which is equivalent to its `name`."
  value       = aws_cloudwatch_metric_alarm.this.id
}

output "name" {
  description = "The name for the CloudWatch metric alarm."
  value       = aws_cloudwatch_metric_alarm.this.alarm_name
}

output "description" {
  description = "The description for the CloudWatch metric alarm."
  value       = aws_cloudwatch_metric_alarm.this.alarm_description
}

output "metric" {
  description = <<EOF
  The metric monitored by the CloudWatch alarm.
    `namespace` - The namespace for the metric associated with the alarm.
    `name` - The name for the metric associated with the alarm.
    `dimensions` - The dimensions for the metric associated with the alarm.

    `statistic` - The statistic for the metric associated with the alarm.
    `unit` - The unit of measure for the statistic.
    `period` - The length, in seconds, used each time the metric is evaluated.
  EOF
  value = {
    namespace  = aws_cloudwatch_metric_alarm.this.namespace
    name       = aws_cloudwatch_metric_alarm.this.metric_name
    dimensions = aws_cloudwatch_metric_alarm.this.dimensions

    statistic = coalesce(aws_cloudwatch_metric_alarm.this.statistic, aws_cloudwatch_metric_alarm.this.extended_statistic)
    unit      = aws_cloudwatch_metric_alarm.this.unit
    period    = aws_cloudwatch_metric_alarm.this.period
  }
}

output "evaluation" {
  description = <<EOF
  The configuration of the CloudWatch alarm state evaluation.
    `operator` - The arithmetic operation to use when comparing the specified metric and threshold.
    `threshold` - The configuration for the threshold to compare with the metric statistic.

    `period` - The number of datapoints over which data is compared to the specified threshold.
    `violation_limit` - The number of datapoints that must be violating to trigger the alarm.

    `missing_data_treatment` - How this alarm is to handle missing data points.
    `low_sample_percentile_treatment` - How to treat percentiles with low samples.
  EOF
  value = {
    operator  = aws_cloudwatch_metric_alarm.this.comparison_operator
    threshold = var.evaluation.threshold

    period          = aws_cloudwatch_metric_alarm.this.evaluation_periods
    violation_limit = aws_cloudwatch_metric_alarm.this.datapoints_to_alarm

    missing_data_treatment = {
      for k, v in local.missing_data_treatment :
      v => k
    }[aws_cloudwatch_metric_alarm.this.treat_missing_data]
    low_sample_percentile_treatment = local.is_percentile ? upper(aws_cloudwatch_metric_alarm.this.evaluate_low_sample_count_percentiles) : null
  }
}

output "trigger" {
  description = <<EOF
  The configuration of the CloudWatch alarm state trigger.
    `enabled` - Indicate whether actions should be executed during any changes to the alarm state of the metric alarm.
    `actions_on_ok` - The set of actions to execute when this alarm transitions to an `OK` state from any other state.
    `actions_on_alarm` - The set of actions to execute when this alarm transitions to an `ALARM` state from any other state.
    `actions_on_insufficient_data` - The set of actions to execute when this alarm transitions to an `INSUFFICIENT_DATA` state from any other state.
  EOF
  value = {
    enabled                      = aws_cloudwatch_metric_alarm.this.actions_enabled
    actions_on_ok                = coalesce(aws_cloudwatch_metric_alarm.this.ok_actions, toset([]))
    actions_on_alarm             = coalesce(aws_cloudwatch_metric_alarm.this.alarm_actions, toset([]))
    actions_on_insufficient_data = coalesce(aws_cloudwatch_metric_alarm.this.insufficient_data_actions, toset([]))
  }
}

output "resource_group" {
  description = "The resource group created to manage resources in this module."
  value = merge(
    {
      enabled = var.resource_group.enabled && var.module_tags_enabled
    },
    (var.resource_group.enabled && var.module_tags_enabled
      ? {
        arn  = module.resource_group[0].arn
        name = module.resource_group[0].name
      }
      : {}
    )
  )
}
