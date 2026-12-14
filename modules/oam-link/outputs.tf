output "region" {
  description = "The AWS region in which the CloudWatch OAM link is created."
  value       = aws_oam_link.this.region
}

output "arn" {
  description = "The ARN of the CloudWatch OAM link."
  value       = aws_oam_link.this.arn
}

output "id" {
  description = "The ID of the CloudWatch OAM link."
  value       = aws_oam_link.this.link_id
}

output "sink" {
  description = <<EOF
  The CloudWatch OAM sink associated with the link.
    `id` - The ID of the sink.
    `arn` - The ARN of the sink.
  EOF
  value = {
    id  = split("/", aws_oam_link.this.sink_identifier)[1]
    arn = aws_oam_link.this.sink_arn
  }
}

output "name" {
  description = "The name used for the OAM link."
  value       = local.metadata.name
}

output "account_label_template" {
  description = "The label template used to identify the source account in the monitoring account."
  value       = aws_oam_link.this.label_template
}

output "account_label" {
  description = "The label of the source account after resolving the template variables."
  value       = aws_oam_link.this.label
}

output "telemetry_types" {
  description = "A set of telemetry types that the source account shares with the monitoring account."
  value       = aws_oam_link.this.resource_types
}

output "log_group_configuration" {
  description = <<EOF
  The configuration for sharing log groups with the monitoring account.
    `filter` - The filter expression that specifies which log groups to share. The value is `""` if no filter is configured.
  EOF
  value = {
    filter = try(aws_oam_link.this.link_configuration[0].log_group_configuration[0].filter, "")
  }
}

output "metric_configuration" {
  description = <<EOF
  The configuration for sharing metrics with the monitoring account.
    `filter` - The filter expression that specifies which metric namespaces to share. The value is `""` if no filter is configured.
  EOF
  value = {
    filter = try(aws_oam_link.this.link_configuration[0].metric_configuration[0].filter, "")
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
