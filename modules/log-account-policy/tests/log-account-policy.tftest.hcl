mock_provider "aws" {}

variables {
  region = "ap-northeast-2"
  name   = "request-index"
  type   = "FIELD_INDEX_POLICY"
  policy = jsonencode({ Fields = ["requestId"] })

  telemetry = {
    enabled = false
  }
}

run "account_wide" {
  command = plan

  assert {
    condition = (
      output.region == var.region && output.name == var.name && output.type == var.type &&
      output.scope == "ALL" && output.selection_criteria == null &&
      jsondecode(aws_cloudwatch_log_account_policy.this.policy_document).Fields[0] == "requestId"
    )
    error_message = "The default policy must cover the account in the selected region."
  }
}

run "scoped_transformer" {
  command = plan

  variables {
    type               = "TRANSFORMER_POLICY"
    policy             = jsonencode([{ parseJSON = {} }, { trimString = { withKeys = ["message"] } }])
    selection_criteria = "LogGroupNamePrefix=\"/app/\""
  }

  assert {
    condition = (
      output.selection_criteria == var.selection_criteria &&
      jsondecode(aws_cloudwatch_log_account_policy.this.policy_document) == jsondecode(var.policy)
    )
    error_message = "The policy must preserve the selection criteria and processor order."
  }
}

run "metric_extraction" {
  command = plan

  variables {
    type               = "METRIC_EXTRACTION_POLICY"
    policy             = jsonencode({ EmbeddedMetricFormat = { Status = "Disabled" } })
    selection_criteria = "LogGroupNamePrefix IN [\"/app/test/\"]"
  }

  assert {
    condition     = output.type == var.type && output.selection_criteria == var.selection_criteria
    error_message = "Metric extraction must be limited to the selected log groups."
  }
}

run "reserved_name" {
  command = plan

  variables {
    name = "aws/request-index"
  }

  expect_failures = [var.name]
}

run "invalid_type" {
  command = plan

  variables {
    type = "INVALID"
  }

  expect_failures = [var.type]
}

run "invalid_document" {
  command = plan

  variables {
    policy = "invalid"
  }

  expect_failures = [var.policy]
}

run "scoped_data_protection" {
  command = plan

  variables {
    type               = "DATA_PROTECTION_POLICY"
    selection_criteria = "LogGroupNamePrefix=\"/app/\""
  }

  expect_failures = [var.selection_criteria]
}

run "blank_selection" {
  command = plan

  variables {
    selection_criteria = " "
  }

  expect_failures = [var.selection_criteria]
}
