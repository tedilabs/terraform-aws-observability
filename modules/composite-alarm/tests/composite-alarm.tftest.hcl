mock_provider "aws" {}

variables {
  region = "ap-northeast-2"
  name   = "api-degraded"
  rule   = "ALARM(\"api-errors\") AND ALARM(\"api-latency\")"

  telemetry = {
    enabled = false
  }
}

run "composite_rule" {
  command = plan

  assert {
    condition     = output.rule == var.rule && output.actions_enabled && length(output.actions_on_alarm) == 0
    error_message = "The alarm must use the supplied rule and default to enabled actions with no targets."
  }

  assert {
    condition     = aws_cloudwatch_composite_alarm.this.tags["module.terraform.io/package"] == "terraform-aws-cloudwatch"
    error_message = "The alarm must carry the CloudWatch package tag."
  }

  assert {
    condition     = output.region == var.region && module.resource_group[0].region == var.region
    error_message = "The alarm and its resource group must use the selected region."
  }
}

run "action_targets" {
  command = plan

  variables {
    actions_enabled              = false
    actions_on_alarm             = ["arn:aws:sns:ap-northeast-2:123456789012:alarm"]
    actions_on_ok                = ["arn:aws:sns:ap-northeast-2:123456789012:ok"]
    actions_on_insufficient_data = ["arn:aws:sns:ap-northeast-2:123456789012:unknown"]
    module_tags_enabled          = false
  }

  assert {
    condition = (
      !output.actions_enabled &&
      output.actions_on_alarm == var.actions_on_alarm &&
      output.actions_on_ok == var.actions_on_ok &&
      output.actions_on_insufficient_data == var.actions_on_insufficient_data
    )
    error_message = "Disabling actions must preserve the targets for each state."
  }

  assert {
    condition     = !output.resource_group.enabled && length(module.resource_group) == 0
    error_message = "Disabling module tags must also disable the resource group."
  }
}
