output "region" {
  description = "The AWS region in which the CloudWatch OAM sink is created."
  value       = aws_oam_sink.this.region
}

output "arn" {
  description = "The ARN of the CloudWatch OAM sink."
  value       = try(aws_oam_sink_policy.this[0].arn, aws_oam_sink.this.arn)
}

output "id" {
  description = "The ID of the CloudWatch OAM sink."
  value       = aws_oam_sink.this.sink_id
}

output "name" {
  description = "The name of the CloudWatch OAM sink."
  value       = aws_oam_sink.this.name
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
