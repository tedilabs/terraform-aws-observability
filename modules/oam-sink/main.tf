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
# CloudWatch OAM Sink
###################################################

resource "aws_oam_sink" "this" {
  region = var.region

  name = var.name

  tags = merge(
    {
      "Name" = local.metadata.name
    },
    local.module_tags,
    var.tags,
  )
}


###################################################
# CloudWatch OAM Sink Policy
###################################################

resource "aws_oam_sink_policy" "this" {
  count = (var.policy != null || var.managed_policy != null) ? 1 : 0

  region = var.region

  sink_identifier = aws_oam_sink.this.arn

  policy = var.policy != null ? var.policy : jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      length(var.managed_policy.allowed_source_accounts) > 0 ? [{
        Effect = "Allow"
        Principal = {
          "AWS" = var.managed_policy.allowed_source_accounts
        }
        Action   = ["oam:CreateLink", "oam:UpdateLink"]
        Resource = "*"
        Condition = {
          "ForAllValues:StringEquals" = {
            "oam:ResourceTypes" = var.managed_policy.telemetry_types
          }
        }
      }] : [],
      length(var.managed_policy.allowed_source_organizations) > 0 ? [{
        Effect    = "Allow"
        Principal = "*"
        Action    = ["oam:CreateLink", "oam:UpdateLink"]
        Resource  = "*"
        Condition = {
          "ForAllValues:StringEquals" = {
            "oam:ResourceTypes" = var.managed_policy.telemetry_types
          }
          StringEquals = {
            "aws:PrincipalOrgID" = var.managed_policy.allowed_source_organizations
          }
        }
      }] : [],
      length(var.managed_policy.allowed_source_organization_paths) > 0 ? [{
        Effect    = "Allow"
        Principal = "*"
        Action    = ["oam:CreateLink", "oam:UpdateLink"]
        Resource  = "*"
        Condition = {
          "ForAllValues:StringEquals" = {
            "oam:ResourceTypes" = var.managed_policy.telemetry_types
          }
          "ForAnyValue:StringEquals" = {
            "aws:PrincipalOrgPaths" = var.managed_policy.allowed_source_organization_paths
          }
        }
      }] : [],
    )
  })
}
