locals {
  metadata = {
    package = "terraform-aws-observability"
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

locals {
  is_percentile = startswith(var.metric.statistic, "p")

  missing_data_treatment = {
    "MISSING"      = "missing"
    "IGNORE"       = "ignore"
    "VIOLATION"    = "breaching"
    "NO_VIOLATION" = "notBreaching"
  }
}


###################################################
# CloudWatch Metric Alarm
###################################################

resource "aws_cloudwatch_metric_alarm" "this" {
  region = var.region

  alarm_name        = var.name
  alarm_description = var.description


  ## Metric
  namespace   = var.metric.namespace
  metric_name = var.metric.name
  dimensions  = var.metric.dimensions

  statistic          = local.is_percentile ? null : var.metric.statistic
  extended_statistic = local.is_percentile ? var.metric.statistic : null
  unit               = var.metric.unit
  period             = var.metric.period


  ## Evaluation
  comparison_operator = var.evaluation.operator
  threshold           = var.evaluation.threshold.value

  evaluation_periods  = var.evaluation.period
  datapoints_to_alarm = var.evaluation.violation_limit

  treat_missing_data                    = local.missing_data_treatment[var.evaluation.missing_data_treatment]
  evaluate_low_sample_count_percentiles = local.is_percentile ? lower(var.evaluation.low_sample_percentile_treatment) : null


  ## Trigger
  actions_enabled = var.trigger.enabled

  ok_actions                = var.trigger.actions_on_ok
  alarm_actions             = var.trigger.actions_on_alarm
  insufficient_data_actions = var.trigger.actions_on_insufficient_data


  tags = merge(
    {
      "Name" = local.metadata.name
    },
    local.module_tags,
    var.tags,
  )
}
