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
    condition     = output.log_group_configuration.filter == "" && output.metric_configuration.filter == ""
    error_message = "Both filter outputs must be empty when the link has no configuration."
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

  assert {
    condition = (
      output.log_group_configuration.filter == aws_oam_link.this.link_configuration[0].log_group_configuration[0].filter &&
      output.metric_configuration.filter == aws_oam_link.this.link_configuration[0].metric_configuration[0].filter
    )
    error_message = "Both filter outputs must match the corresponding OAM link filters."
  }
}

run "log_group_filter_only" {
  command = plan

  variables {
    log_group_configuration = { filter = "LogGroupName = 'app'" }
  }

  assert {
    condition = (
      output.log_group_configuration.filter == aws_oam_link.this.link_configuration[0].log_group_configuration[0].filter &&
      output.metric_configuration.filter == ""
    )
    error_message = "Only the log group filter must be populated."
  }
}

run "metric_filter_only" {
  command = plan

  variables {
    metric_configuration = { filter = "Namespace = 'AWS/Lambda'" }
  }

  assert {
    condition = (
      output.log_group_configuration.filter == "" &&
      output.metric_configuration.filter == aws_oam_link.this.link_configuration[0].metric_configuration[0].filter
    )
    error_message = "Only the metric filter must be populated."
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

run "govcloud_sink" {
  command = plan

  variables {
    region = "us-gov-west-1"
    sink   = "arn:aws-us-gov:oam:us-gov-west-1:111122223333:sink/01234567-89ab-cdef-0123-456789abcdef"
  }
}

run "china_sink" {
  command = plan

  variables {
    region = "cn-north-1"
    sink   = "arn:aws-cn:oam:cn-north-1:111122223333:sink/01234567-89ab-cdef-0123-456789abcdef"
  }
}

run "malformed_sink_arn" {
  command = plan

  variables {
    sink = "arn:aws:oam:broken"
  }

  expect_failures = [var.sink]
}

run "wrong_sink_service" {
  command = plan

  variables {
    sink = "arn:aws:logs:ap-northeast-2:111122223333:sink/01234567-89ab-cdef-0123-456789abcdef"
  }

  expect_failures = [var.sink]
}

run "link_instead_of_sink" {
  command = plan

  variables {
    sink = "arn:aws:oam:ap-northeast-2:111122223333:link/01234567-89ab-cdef-0123-456789abcdef"
  }

  expect_failures = [var.sink]
}

run "empty_sink_id" {
  command = plan

  variables {
    sink = "arn:aws:oam:ap-northeast-2:111122223333:sink/"
  }

  expect_failures = [var.sink]
}

run "nested_sink_path" {
  command = plan

  variables {
    sink = "arn:aws:oam:ap-northeast-2:111122223333:sink/example/extra"
  }

  expect_failures = [var.sink]
}
