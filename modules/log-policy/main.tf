locals {
  metadata = {
    package = "terraform-aws-cloudwatch"
    version = trimspace(file("${path.module}/../../VERSION"))
    module  = basename(path.module)
    name    = var.name
  }
}


###################################################
# Resource Policy of CloudWatch Logs
###################################################

resource "aws_cloudwatch_log_resource_policy" "this" {
  region = var.region

  policy_name  = var.scope == "ACCOUNT" ? var.name : null
  resource_arn = var.scope == "RESOURCE" ? "${local.log_group_arn_prefix}:${var.name}" : null

  policy_document = data.aws_iam_policy_document.this.json

  lifecycle {
    precondition {
      condition     = var.service != "route53.amazonaws.com" || local.region == "us-east-1"
      error_message = "Route 53 public DNS query logging requires the CloudWatch Logs resource policy in us-east-1."
    }
  }
}
