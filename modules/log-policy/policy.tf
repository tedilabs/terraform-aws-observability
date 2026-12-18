data "aws_caller_identity" "this" {}
data "aws_partition" "this" {}
data "aws_region" "this" {
  region = var.region
}

locals {
  account_id = data.aws_caller_identity.this.account_id
  region     = data.aws_region.this.region

  log_group_arn_prefix = "arn:${data.aws_partition.this.partition}:logs:${local.region}:${local.account_id}:log-group"
  statements = [
    for idx, statement in var.statements : merge(statement, {
      sid        = var.scope == "RESOURCE" ? "Statement${idx}" : "${var.name}-${idx}"
      log_groups = var.scope == "RESOURCE" ? toset([var.name]) : statement.log_groups
    })
  ]
}

###################################################
# Resource Policy
###################################################

data "aws_iam_policy_document" "this" {
  dynamic "statement" {
    for_each = local.statements

    content {
      sid = statement.value.sid

      actions = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
      ]

      resources = formatlist("${local.log_group_arn_prefix}:%s", [
        for log_group in statement.value.log_groups :
        can(regex("^[^:*?]+$", log_group)) ? "${log_group}:*" : log_group
      ])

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
