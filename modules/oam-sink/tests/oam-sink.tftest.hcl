mock_provider "aws" {
  override_during = plan

  # Use distinct values to verify which resource supplies the output.
  mock_resource "aws_oam_sink" {
    defaults = {
      arn = "arn:aws:oam:ap-northeast-2:111122223333:sink/11111111-1111-1111-1111-111111111111"
    }
  }

  mock_resource "aws_oam_sink_policy" {
    defaults = {
      arn = "arn:aws:oam:ap-northeast-2:111122223333:sink/22222222-2222-2222-2222-222222222222"
    }
  }
}

variables {
  region = "ap-northeast-2"
  name   = "monitoring"

  telemetry = { enabled = false }
}

run "standalone_sink" {
  command = plan

  assert {
    condition     = output.arn == aws_oam_sink.this.arn
    error_message = "A standalone sink must return its own ARN."
  }

  assert {
    condition = (
      length(aws_oam_sink_policy.this) == 0 &&
      output.region == var.region && module.resource_group[0].region == var.region &&
      aws_oam_sink.this.tags["module.terraform.io/package"] == "terraform-aws-cloudwatch"
    )
    error_message = "A standalone sink must respect the selected region and module tags without managing a policy."
  }
}

run "generated_policy" {
  command = plan

  variables {
    managed_policy = {
      telemetry_types                   = ["AWS::CloudWatch::Metric", "AWS::ApplicationSignals::Service"]
      allowed_source_accounts           = ["111122223333"]
      allowed_source_organizations      = ["o-1234567890"]
      allowed_source_organization_paths = ["o-1234567890/r-abcd/ou-abcd-12345678/"]
    }
  }

  assert {
    condition     = output.arn == aws_oam_sink_policy.this[0].arn
    error_message = "The sink ARN must come from the generated policy."
  }

  assert {
    condition = (
      aws_oam_sink_policy.this[0].region == var.region &&
      one(jsondecode(aws_oam_sink_policy.this[0].policy).Statement[0].Principal.AWS) == one(var.managed_policy.allowed_source_accounts) &&
      one(jsondecode(aws_oam_sink_policy.this[0].policy).Statement[1].Condition.StringEquals["aws:PrincipalOrgID"]) == one(var.managed_policy.allowed_source_organizations) &&
      one(jsondecode(aws_oam_sink_policy.this[0].policy).Statement[2].Condition["ForAnyValue:StringEquals"]["aws:PrincipalOrgPaths"]) == one(var.managed_policy.allowed_source_organization_paths)
    )
    error_message = "The policy must grant access to the configured accounts, organizations and paths in the sink region."
  }

  assert {
    condition = alltrue([
      for statement in jsondecode(aws_oam_sink_policy.this[0].policy).Statement :
      toset(statement.Condition["ForAllValues:StringEquals"]["oam:ResourceTypes"]) == var.managed_policy.telemetry_types
    ])
    error_message = "Every generated statement must restrict the requested telemetry types."
  }
}

run "account_only_policy" {
  command = plan

  variables {
    managed_policy = {
      telemetry_types         = ["AWS::Logs::LogGroup"]
      allowed_source_accounts = ["111122223333"]
    }
  }

  assert {
    condition     = one(jsondecode(aws_oam_sink_policy.this[0].policy).Statement).Principal.AWS == ["111122223333"]
    error_message = "An account-only policy must contain a single account grant."
  }
}

run "empty_telemetry_types" {
  command = plan

  variables {
    managed_policy = {
      telemetry_types         = []
      allowed_source_accounts = ["111122223333"]
    }
  }

  expect_failures = [var.managed_policy]
}

run "invalid_telemetry_type" {
  command = plan

  variables {
    managed_policy = {
      telemetry_types              = ["AWS::Invalid::Type"]
      allowed_source_organizations = ["o-1234567890"]
    }
  }

  expect_failures = [var.managed_policy]
}

run "missing_sources" {
  command = plan

  variables {
    managed_policy = {
      telemetry_types = ["AWS::CloudWatch::Metric"]
    }
  }

  expect_failures = [var.managed_policy]
}

run "custom_policy" {
  command = plan

  variables {
    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Effect    = "Deny"
        Principal = "*"
        Action    = ["oam:CreateLink", "oam:UpdateLink"]
        Resource  = "*"
      }]
    })
    module_tags_enabled = false
  }

  assert {
    condition     = output.arn == aws_oam_sink_policy.this[0].arn
    error_message = "The sink ARN must come from the custom policy."
  }

  assert {
    condition     = jsondecode(aws_oam_sink_policy.this[0].policy) == jsondecode(var.policy) && length(module.resource_group) == 0
    error_message = "The custom policy must be used as supplied without requiring module tags or generated permissions."
  }
}

run "conflicting_policies" {
  command = plan

  variables {
    policy = "{}"
    managed_policy = {
      telemetry_types         = ["AWS::CloudWatch::Metric"]
      allowed_source_accounts = ["111122223333"]
    }
  }

  expect_failures = [var.policy]
}
