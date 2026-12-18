mock_provider "aws" {}

variables {
  region = "ap-northeast-2"
  name   = "weekly-maintenance"

  schedule = {
    expression  = "cron(0 18 * * FRI)"
    duration    = "P2DT12H"
    timezone    = "Asia/Seoul"
    start_date  = "2030-01-01T00:00:00Z"
    expire_date = "2030-12-31T23:59:00Z"
  }

  telemetry = { enabled = false }
}

run "recurring_window" {
  command = plan

  variables {
    alarm_names = ["api-latency", "api-errors", "api-errors"]
  }

  assert {
    condition     = output.schedule == var.schedule && output.alarm_names == toset(["api-errors", "api-latency"])
    error_message = "The recurring rule must preserve the schedule, date limits and distinct alarm names."
  }

  assert {
    condition = (
      output.region == var.region && output.name == var.name &&
      aws_cloudwatch_alarm_mute_rule.this.tags["module.terraform.io/package"] == "terraform-aws-cloudwatch"
    )
    error_message = "The rule must use the selected region, name and module tags."
  }
}

run "one_time_window_without_targets" {
  command = plan

  variables {
    schedule = {
      expression = "at(2030-01-01T02:00)"
      duration   = "PT1M"
    }

    module_tags_enabled = false
    tags                = { team = "platform" }
  }

  assert {
    condition = (
      output.schedule.expression == var.schedule.expression && output.schedule.timezone == "UTC" &&
      output.schedule.start_date == null && output.schedule.expire_date == null &&
      length(aws_cloudwatch_alarm_mute_rule.this.mute_targets) == 0 && length(output.alarm_names) == 0
    )
    error_message = "A one-time rule must default to UTC with no date limits or mute targets."
  }

  assert {
    condition     = aws_cloudwatch_alarm_mute_rule.this.tags == tomap({ Name = var.name, team = "platform" })
    error_message = "Disabling module tags must preserve the name and custom tags."
  }
}

run "maximum_duration_and_targets" {
  command = plan

  variables {
    schedule    = { expression = "cron(0 2 1 * *)", duration = "P15D" }
    alarm_names = [for i in range(100) : "api-${i}"]
  }

  assert {
    condition     = output.schedule.duration == "P15D" && length(output.alarm_names) == 100
    error_message = "The rule must support a 15-day window and 100 alarms."
  }
}

run "one_time_window_with_date_limit" {
  command = plan

  variables {
    schedule = {
      expression = "at(2030-01-01T02:00)"
      duration   = "PT1H"
      start_date = "2030-01-01T00:00:00Z"
    }
  }

  expect_failures = [var.schedule]
}

run "reversed_dates" {
  command = plan

  variables {
    schedule = {
      expression  = "cron(0 2 * * SUN)"
      duration    = "PT1H"
      start_date  = "2030-01-01T00:00:00Z"
      expire_date = "2030-01-01T01:00:00+09:00"
    }
  }

  expect_failures = [var.schedule]
}

run "six_field_cron" {
  command = plan

  variables {
    schedule = { expression = "cron(0 2 ? * SUN *)", duration = "PT1H" }
  }

  expect_failures = [var.schedule]
}

run "invalid_duration" {
  command = plan

  variables {
    schedule = { expression = "cron(0 2 1 * *)", duration = "P1H" }
  }

  expect_failures = [var.schedule]
}

run "duration_too_long" {
  command = plan

  variables {
    schedule = { expression = "cron(0 2 1 * *)", duration = "P15DT1M" }
  }

  expect_failures = [aws_cloudwatch_alarm_mute_rule.this]
}

run "duration_too_short" {
  command = plan

  variables {
    schedule = { expression = "cron(0 2 1 * *)", duration = "PT30S" }
  }

  expect_failures = [aws_cloudwatch_alarm_mute_rule.this]
}

run "alarm_arn" {
  command = plan

  variables {
    alarm_names = ["arn:aws:cloudwatch:ap-northeast-2:123456789012:alarm:api-errors"]
  }

  expect_failures = [var.alarm_names]
}

run "too_many_alarms" {
  command = plan

  variables {
    alarm_names = [for i in range(101) : "api-${i}"]
  }

  expect_failures = [var.alarm_names]
}
