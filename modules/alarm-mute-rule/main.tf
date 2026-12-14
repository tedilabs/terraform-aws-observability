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
# CloudWatch Alarm Mute Rule
###################################################

locals {
  duration_seconds = try(sum([
    for part in regexall("(\\d+)([DHMS])", var.schedule.duration) :
    tonumber(part[0]) * { D = 86400, H = 3600, M = 60, S = 1 }[part[1]]
  ]), 0)
}

resource "aws_cloudwatch_alarm_mute_rule" "this" {
  region = var.region

  name        = var.name
  description = var.description

  start_date  = var.schedule.start_date
  expire_date = var.schedule.expire_date

  rule {
    schedule {
      expression = var.schedule.expression
      duration   = var.schedule.duration
      timezone   = var.schedule.timezone
    }
  }

  dynamic "mute_targets" {
    for_each = length(var.alarm_names) > 0 ? [var.alarm_names] : []

    content {
      alarm_names = mute_targets.value
    }
  }

  tags = merge(
    {
      "Name" = local.metadata.name
    },
    local.module_tags,
    var.tags,
  )

  lifecycle {
    precondition {
      condition     = local.duration_seconds >= 60 && local.duration_seconds <= 15 * 86400
      error_message = "`schedule.duration` must be between 1 minute (`PT1M`) and 15 days (`P15D`)."
    }
  }
}
