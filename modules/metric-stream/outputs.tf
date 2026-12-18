output "region" {
  description = "The AWS region in which the CloudWatch metric stream is created."
  value       = aws_cloudwatch_metric_stream.this.region
}

output "arn" {
  description = "The ARN of the CloudWatch metric stream."
  value       = aws_cloudwatch_metric_stream.this.arn
}

output "id" {
  description = "The ID of the CloudWatch metric stream."
  value       = aws_cloudwatch_metric_stream.this.id
}

output "name" {
  description = "The name of the CloudWatch metric stream."
  value       = aws_cloudwatch_metric_stream.this.name
}

output "state" {
  description = "The current state of the CloudWatch metric stream."
  value       = aws_cloudwatch_metric_stream.this.state
}

output "firehose_delivery_stream" {
  description = "The ARN of the Amazon Data Firehose delivery stream to which CloudWatch sends the metrics."
  value       = aws_cloudwatch_metric_stream.this.firehose_arn
}

output "service_role" {
  description = "The ARN of the IAM role that CloudWatch assumes to write metrics to the Firehose delivery stream."
  value       = aws_cloudwatch_metric_stream.this.role_arn
}

output "output_format" {
  description = "The output format of the metric stream."
  value       = aws_cloudwatch_metric_stream.this.output_format
}

output "linked_accounts_metrics_enabled" {
  description = "Whether the metric stream includes metrics from linked source accounts."
  value       = aws_cloudwatch_metric_stream.this.include_linked_accounts_metrics
}

output "include_filters" {
  description = "A map of metric namespaces to sets of metric names to include in the metric stream."
  value = {
    for filter in aws_cloudwatch_metric_stream.this.include_filter :
    filter.namespace => filter.metric_names
  }
}

output "exclude_filters" {
  description = "A map of metric namespaces to sets of metric names to exclude from the metric stream."
  value = {
    for filter in aws_cloudwatch_metric_stream.this.exclude_filter :
    filter.namespace => filter.metric_names
  }
}

output "statistics_configurations" {
  description = <<EOF
  A set of configurations for additional statistics to include in the metric stream.
    `additional_statistics` - A set of additional statistics to stream for the selected metrics.
    `include_metrics` - A set of metrics for which to stream the additional statistics.
      `namespace` - The metric namespace.
      `name` - The metric name.
  EOF
  value = toset([
    for configuration in aws_cloudwatch_metric_stream.this.statistics_configuration : {
      additional_statistics = configuration.additional_statistics
      include_metrics = toset([
        for metric in configuration.include_metric : {
          namespace = metric.namespace
          name      = metric.metric_name
        }
      ])
    }
  ])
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
