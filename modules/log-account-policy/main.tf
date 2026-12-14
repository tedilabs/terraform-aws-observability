locals {
  metadata = {
    package = "terraform-aws-cloudwatch"
    version = trimspace(file("${path.module}/../../VERSION"))
    module  = basename(path.module)
    name    = var.name
  }
}


###################################################
# CloudWatch Logs Account Policy
###################################################

resource "aws_cloudwatch_log_account_policy" "this" {
  region = var.region

  policy_name     = var.name
  policy_type     = var.type
  policy_document = var.policy

  scope              = "ALL"
  selection_criteria = var.selection_criteria
}
