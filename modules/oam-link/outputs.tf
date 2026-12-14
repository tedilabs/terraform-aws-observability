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
  description = "The ID and ARN of the sink for this link."
  value = {
    id  = split("/", aws_oam_link.this.sink_identifier)[1]
    arn = aws_oam_link.this.sink_arn
  }
}

output "name" {
  description = "The name used for the OAM link tags and resource group."
  value       = local.metadata.name
}

output "account_label_template" {
  description = "The label template configured for the source account."
  value       = aws_oam_link.this.label_template
}

output "account_label" {
  description = "The resolved label of the source account."
  value       = aws_oam_link.this.label
}

output "telemetry_types" {
  description = "A set of the telemetry types that the source account shares with the monitoring account."
  value       = aws_oam_link.this.resource_types
}

output "log_group_configuration" {
  description = "The filter configuration for shared log groups."
  value       = var.log_group_configuration
}

output "metric_configuration" {
  description = "The filter configuration for shared metric namespaces."
  value       = var.metric_configuration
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
