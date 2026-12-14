mock_provider "aws" {}

variables {
  region = "ap-northeast-2"
  name   = "workload"
  sink   = "arn:aws:oam:ap-northeast-2:111122223333:sink/01234567-89ab-cdef-0123-456789abcdef"

  telemetry_types = ["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup"]
  telemetry       = { enabled = false }
}

run "unfiltered_link" {
  command = plan

  assert {
    condition = (
      output.sink.id == "01234567-89ab-cdef-0123-456789abcdef" &&
      output.account_label_template == "$AccountName" &&
      length(aws_oam_link.this.link_configuration) == 0
    )
    error_message = "An unfiltered link must expose the sink ID and default label template without a configuration block."
  }

  assert {
    condition = (
      output.region == var.region && module.resource_group[0].region == var.region &&
      aws_oam_link.this.tags["module.terraform.io/package"] == "terraform-aws-cloudwatch"
    )
    error_message = "The link and resource group must use the selected region and module tags."
  }
}

run "filtered_link" {
  command = plan

  variables {
    log_group_configuration = { filter = "LogGroupName LIKE '/aws/lambda/%'" }
    metric_configuration    = { filter = "Namespace = 'AWS/Lambda'" }
    module_tags_enabled     = false
  }

  assert {
    condition = (
      aws_oam_link.this.link_configuration[0].log_group_configuration[0].filter == var.log_group_configuration.filter &&
      aws_oam_link.this.link_configuration[0].metric_configuration[0].filter == var.metric_configuration.filter &&
      length(module.resource_group) == 0
    )
    error_message = "Both filters must be forwarded even when module tags are disabled."
  }
}

run "missing_telemetry_types" {
  command = plan

  variables {
    telemetry_types = []
  }

  expect_failures = [var.telemetry_types]
}

run "filters_without_matching_telemetry" {
  command = plan

  variables {
    telemetry_types         = ["AWS::XRay::Trace"]
    log_group_configuration = { filter = "LogGroupName = 'app'" }
    metric_configuration    = { filter = "Namespace = 'AWS/Lambda'" }
  }

  expect_failures = [var.log_group_configuration, var.metric_configuration]
}

run "invalid_label" {
  command = plan

  variables {
    account_label = ""
  }

  expect_failures = [var.account_label]
}

run "invalid_sink" {
  command = plan

  variables {
    sink = "01234567-89ab-cdef-0123-456789abcdef"
  }

  expect_failures = [var.sink]
}
