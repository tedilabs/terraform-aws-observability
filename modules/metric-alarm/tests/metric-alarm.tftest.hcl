mock_provider "aws" {}

variables {
  region = "ap-northeast-2"
  name   = "api-latency"

  metric = {
    namespace = "AWS/ApiGateway"
    name      = "Latency"
    statistic = "Average"
    period    = 60
  }

  evaluation = {
    operator  = "GreaterThanThreshold"
    threshold = { value = 500 }
  }

  telemetry = {
    enabled = false
  }
}

run "standard_statistic" {
  command = plan

  assert {
    condition = (
      aws_cloudwatch_metric_alarm.this.statistic == "Average" &&
      aws_cloudwatch_metric_alarm.this.extended_statistic == null &&
      aws_cloudwatch_metric_alarm.this.threshold == 500 &&
      output.evaluation.missing_data_treatment == "MISSING" &&
      output.evaluation.low_sample_percentile_treatment == null
    )
    error_message = "An average alarm must use a static threshold and omit percentile settings."
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.this.tags["module.terraform.io/package"] == "terraform-aws-cloudwatch"
    error_message = "The alarm must carry the CloudWatch package tag."
  }

  assert {
    condition     = output.region == var.region && module.resource_group[0].region == var.region
    error_message = "The alarm and its resource group must use the selected region."
  }
}

run "percentile" {
  command = plan

  variables {
    metric = {
      namespace = "AWS/ApiGateway"
      name      = "Latency"
      statistic = "p99"
      period    = 60
    }
  }

  assert {
    condition = (
      aws_cloudwatch_metric_alarm.this.statistic == null &&
      aws_cloudwatch_metric_alarm.this.extended_statistic == "p99" &&
      output.metric.statistic == "p99" &&
      output.evaluation.low_sample_percentile_treatment == "EVALUATE"
    )
    error_message = "Percentiles must use extended_statistic and evaluate low samples by default."
  }
}

run "two_out_of_three" {
  command = plan

  variables {
    evaluation = {
      operator               = "GreaterThanThreshold"
      threshold              = { value = 500 }
      period                 = 3
      violation_limit        = 2
      missing_data_treatment = "NO_VIOLATION"
    }
    trigger = {
      actions_on_alarm = ["arn:aws:sns:ap-northeast-2:123456789012:latency"]
    }
    resource_group = { enabled = false }
  }

  assert {
    condition = (
      output.evaluation.period == 3 && output.evaluation.violation_limit == 2 &&
      aws_cloudwatch_metric_alarm.this.treat_missing_data == "notBreaching" &&
      output.trigger.actions_on_alarm == var.trigger.actions_on_alarm &&
      length(module.resource_group) == 0
    )
    error_message = "The alarm must respect its evaluation, trigger, and resource group settings."
  }
}

run "invalid_violation_limit" {
  command = plan

  variables {
    evaluation = {
      operator        = "GreaterThanThreshold"
      threshold       = { value = 500 }
      period          = 2
      violation_limit = 3
    }
  }

  expect_failures = [var.evaluation]
}

run "unsupported_anomaly_detection" {
  command = plan

  variables {
    evaluation = {
      operator  = "GreaterThanUpperThreshold"
      threshold = { type = "ANOMALY_DETECTION_BAND" }
    }
  }

  expect_failures = [var.evaluation]
}

run "missing_static_threshold" {
  command = plan

  variables {
    evaluation = {
      operator  = "GreaterThanThreshold"
      threshold = {}
    }
  }

  expect_failures = [var.evaluation]
}
