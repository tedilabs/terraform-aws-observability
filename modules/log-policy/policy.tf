data "aws_caller_identity" "this" {}
data "aws_partition" "this" {}
data "aws_region" "this" {
  region = var.region
}

locals {
  account_id = data.aws_caller_identity.this.account_id
  region     = data.aws_region.this.region
}

###################################################
# Resource Policy
###################################################

data "aws_iam_policy_document" "this" {
  dynamic "statement" {
    for_each = [
      for statement in var.statements : merge(statement, {
        log_groups = [
          for log_group in statement.log_groups :
          can(regex("^[^:*?]+$", log_group)) ? "${log_group}:*" : log_group
        ]
      })
    ]

    content {
      sid = "${var.name}-${statement.key}"

      actions = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
      ]

      resources = [
        for log_group in statement.value.log_groups :
        "arn:${data.aws_partition.this.partition}:logs:${local.region}:${local.account_id}:log-group:${log_group}"
      ]

      principals {
        identifiers = var.service == "events.amazonaws.com" ? [var.service, "delivery.logs.amazonaws.com"] : [var.service]
        type        = "Service"
      }

      dynamic "condition" {
        for_each = try([statement.value.account_whitelist], [])

        content {
          test     = "StringEquals"
          variable = "aws:SourceAccount"
          values   = condition.value
        }
      }

      dynamic "condition" {
        for_each = try([statement.value.resource_whitelist], [])

        content {
          test     = "ArnLike"
          variable = "aws:SourceArn"
          values   = condition.value
        }
      }
    }
  }
}
