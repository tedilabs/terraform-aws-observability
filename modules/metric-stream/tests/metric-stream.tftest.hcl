mock_provider "aws" {}

variables {
  region                   = "ap-northeast-2"
  name                     = "application-metrics"
  firehose_delivery_stream = "arn:aws:firehose:ap-northeast-2:111122223333:deliverystream/metrics"
  service_role             = "arn:aws:iam::111122223333:role/cloudwatch/metric-stream"
  telemetry                = { enabled = false }
}

run "unfiltered_stream" {
  command = plan

  assert {
    condition = (
      output.name == var.name &&
      output.firehose_delivery_stream == var.firehose_delivery_stream &&
      output.service_role == var.service_role &&
      output.output_format == "json"
    )
    error_message = "The stream must use the specified delivery stream and service role with JSON output by default."
  }

  assert {
    condition = (
      !output.linked_accounts_metrics_enabled &&
      length(output.include_filters) == 0 && length(output.exclude_filters) == 0 &&
      length(output.statistics_configurations) == 0
    )
    error_message = "The stream must default to all local metrics without additional statistics."
  }

  assert {
    condition = (
      output.region == var.region && module.resource_group[0].region == var.region &&
      aws_cloudwatch_metric_stream.this.tags["module.terraform.io/package"] == "terraform-aws-cloudwatch"
    )
    error_message = "The stream and resource group must use the selected region and module tags."
  }
}

run "include_metrics_and_statistics" {
  command = plan

  variables {
    output_format                   = "opentelemetry1.0"
    linked_accounts_metrics_enabled = true
    include_filters = {
      "AWS/Lambda" = ["Duration", "Errors"]
      "AWS/SQS"    = []
    }
    statistics_configurations = [
      {
        additional_statistics = ["p95", "p99.9"]
        include_metrics       = [{ namespace = "AWS/Lambda", name = "Duration" }]
      },
    ]
  }

  assert {
    condition = (
      output.output_format == "opentelemetry1.0" && output.linked_accounts_metrics_enabled &&
      output.include_filters["AWS/Lambda"] == toset(["Duration", "Errors"]) &&
      length(output.include_filters["AWS/SQS"]) == 0 &&
      length(output.exclude_filters) == 0
    )
    error_message = "The monitoring account stream must include only the selected Lambda metrics and all SQS metrics."
  }

  assert {
    condition = (
      one(one(aws_cloudwatch_metric_stream.this.statistics_configuration).include_metric).metric_name == "Duration" &&
      output.statistics_configurations == var.statistics_configurations
    )
    error_message = "The stream must send both percentiles for Lambda duration."
  }
}

run "exclude_metrics" {
  command = plan

  variables {
    module_tags_enabled = false
    exclude_filters = {
      "AWS/EC2" = ["CPUUtilization"]
    }
  }

  assert {
    condition = (
      length(module.resource_group) == 0 &&
      length(output.include_filters) == 0 &&
      output.exclude_filters["AWS/EC2"] == toset(["CPUUtilization"])
    )
    error_message = "The exclusion filter must work when module tags and the resource group are disabled."
  }
}

run "json_statistics" {
  command = plan

  variables {
    statistics_configurations = [{
      additional_statistics = ["IQM", "TM(10%:90%)"]
      include_metrics = [
        { namespace = "AWS/Lambda", name = "Duration" },
        { namespace = "AWS/ApiGateway", name = "Latency" },
      ]
    }]
  }

  assert {
    condition     = output.statistics_configurations == var.statistics_configurations
    error_message = "JSON streams must support non-percentile statistics for multiple metrics."
  }
}

run "govcloud_destination" {
  command = plan

  variables {
    region                   = "us-gov-west-1"
    firehose_delivery_stream = "arn:aws-us-gov:firehose:us-gov-west-1:111122223333:deliverystream/metrics"
    service_role             = "arn:aws-us-gov:iam::111122223333:role/metrics"
    output_format            = "opentelemetry0.7"
  }
}

run "invalid_name_and_format" {
  command = plan

  variables {
    name          = "invalid/name"
    output_format = "csv"
  }

  expect_failures = [var.name, var.output_format]
}

run "wrong_arn_services" {
  command = plan

  variables {
    firehose_delivery_stream = "arn:aws:kinesis:ap-northeast-2:111122223333:deliverystream/metrics"
    service_role             = "arn:aws:sts::111122223333:role/metrics"
  }

  expect_failures = [var.firehose_delivery_stream, var.service_role]
}

run "wrong_arn_resources" {
  command = plan

  variables {
    firehose_delivery_stream = "arn:aws:firehose:ap-northeast-2:111122223333:stream/metrics"
    service_role             = "arn:aws:iam::111122223333:policy/metrics"
  }

  expect_failures = [var.firehose_delivery_stream, var.service_role]
}

run "malformed_arns" {
  command = plan

  variables {
    firehose_delivery_stream = "arn:aws:firehose:broken"
    service_role             = "metrics"
  }

  expect_failures = [var.firehose_delivery_stream, var.service_role]
}

run "conflicting_filters" {
  command = plan

  variables {
    include_filters = { "AWS/Lambda" = [] }
    exclude_filters = { "AWS/SQS" = [] }
  }

  expect_failures = [var.exclude_filters]
}

run "filter_name_limit" {
  command = plan

  variables {
    exclude_filters = { "Custom" = [for index in range(999) : "metric-${index}"] }
  }

  assert {
    condition     = length(output.exclude_filters["Custom"]) == 999
    error_message = "A namespace and 999 metric names must fit within the 1,000-name limit."
  }
}

run "too_many_filter_names" {
  command = plan

  variables {
    include_filters = { "Custom" = [for index in range(1000) : "metric-${index}"] }
  }

  expect_failures = [var.include_filters]
}

run "empty_statistics" {
  command = plan

  variables {
    statistics_configurations = [{
      additional_statistics = []
      include_metrics       = [{ namespace = "AWS/Lambda", name = "Duration" }]
    }]
  }

  expect_failures = [var.statistics_configurations]
}

run "missing_metrics" {
  command = plan

  variables {
    statistics_configurations = [{
      additional_statistics = ["p95"]
      include_metrics       = []
    }]
  }

  expect_failures = [var.statistics_configurations]
}

run "non_percentile_with_opentelemetry" {
  command = plan

  variables {
    output_format = "opentelemetry1.0"
    statistics_configurations = [{
      additional_statistics = ["IQM"]
      include_metrics       = [{ namespace = "AWS/Lambda", name = "Duration" }]
    }]
  }

  expect_failures = [var.statistics_configurations]
}
