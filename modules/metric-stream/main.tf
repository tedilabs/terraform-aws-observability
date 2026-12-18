locals {
  metadata = {
    package = "terraform-aws-cloudwatch"
    version = trimspace(file("${path.module}/../../VERSION"))
    module  = basename(path.module)
    name    = var.name
  }
  module_tags = var.module_tags_enabled ? {
    "module.terraform.io/package"   = local.metadata.package
    "module.terraform.io/version"   = local.metadata.version
    "module.terraform.io/name"      = local.metadata.module
    "module.terraform.io/full-name" = "${local.metadata.package}/${local.metadata.module}"
    "module.terraform.io/instance"  = local.metadata.name
  } : {}
}


###################################################
# CloudWatch Metric Stream
###################################################

resource "aws_cloudwatch_metric_stream" "this" {
  region = var.region

  name          = var.name
  firehose_arn  = var.firehose_delivery_stream
  role_arn      = var.service_role
  output_format = var.output_format

  include_linked_accounts_metrics = var.linked_accounts_metrics_enabled

  dynamic "include_filter" {
    for_each = var.include_filters

    content {
      namespace    = include_filter.key
      metric_names = include_filter.value
    }
  }
  dynamic "exclude_filter" {
    for_each = var.exclude_filters

    content {
      namespace    = exclude_filter.key
      metric_names = exclude_filter.value
    }
  }

  dynamic "statistics_configuration" {
    for_each = var.statistics_configurations

    content {
      additional_statistics = statistics_configuration.value.additional_statistics

      dynamic "include_metric" {
        for_each = statistics_configuration.value.include_metrics

        content {
          namespace   = include_metric.value.namespace
          metric_name = include_metric.value.name
        }
      }
    }
  }

  tags = merge(
    {
      "Name" = local.metadata.name
    },
    local.module_tags,
    var.tags,
  )
}
