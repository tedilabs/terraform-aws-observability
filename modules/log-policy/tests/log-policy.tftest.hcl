provider "aws" {
  alias  = "govcloud"
  region = "us-gov-west-1"

  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

provider "aws" {
  region = "us-east-1"

  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

override_data {
  target = data.aws_caller_identity.this
  values = { account_id = "111122223333" }
}

variables {
  name       = "delivery"
  service    = "delivery.logs.amazonaws.com"
  statements = [{ log_groups = ["/aws/test/*"] }]

  telemetry = {
    enabled = false
  }
}

run "opensearch_actions" {
  command = plan

  variables {
    service = "es.amazonaws.com"
  }

  assert {
    condition = toset(jsondecode(aws_cloudwatch_log_resource_policy.this.policy_document).Statement[0].Action) == toset([
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ])
    error_message = "OpenSearch must only be allowed to create log streams and put log events."
  }
}

run "eventbridge_principals" {
  command = plan

  variables {
    service = "events.amazonaws.com"
  }

  assert {
    condition = toset(jsondecode(aws_cloudwatch_log_resource_policy.this.policy_document).Statement[0].Principal.Service) == toset([
      "events.amazonaws.com",
      "delivery.logs.amazonaws.com",
    ])
    error_message = "EventBridge must allow both the Events and Logs delivery service principals."
  }
}

run "provider_region" {
  command = plan

  variables {
    statements = [{
      log_groups = [
        "/aws/test/app",
        "/aws/test/*",
        "/aws/test/other:*",
        "/aws/test/limited:log-stream:worker",
      ]
    }]
  }

  assert {
    condition     = output.region == "us-east-1"
    error_message = "The policy must default to the provider region."
  }

  assert {
    condition = toset(jsondecode(aws_cloudwatch_log_resource_policy.this.policy_document).Statement[0].Resource) == toset([
      "arn:aws:logs:us-east-1:111122223333:log-group:/aws/test/app:*",
      "arn:aws:logs:us-east-1:111122223333:log-group:/aws/test/*",
      "arn:aws:logs:us-east-1:111122223333:log-group:/aws/test/other:*",
      "arn:aws:logs:us-east-1:111122223333:log-group:/aws/test/limited:log-stream:worker",
    ])
    error_message = "The policy must include streams for exact group names and preserve existing patterns in the provider region."
  }
}

run "govcloud_partition" {
  command = plan

  providers = {
    aws = aws.govcloud
  }

  assert {
    condition     = jsondecode(aws_cloudwatch_log_resource_policy.this.policy_document).Statement[0].Resource == "arn:aws-us-gov:logs:us-gov-west-1:111122223333:log-group:/aws/test/*"
    error_message = "The log group ARN must use the AWS GovCloud partition."
  }
}

run "explicit_region" {
  command = plan

  variables {
    region = "ap-northeast-2"
  }

  assert {
    condition = (
      output.region == "ap-northeast-2" &&
      jsondecode(aws_cloudwatch_log_resource_policy.this.policy_document).Statement[0].Resource == "arn:aws:logs:ap-northeast-2:111122223333:log-group:/aws/test/*"
    )
    error_message = "The policy and log group ARN must use the specified region."
  }
}

run "route53_us_east_1" {
  command = plan

  variables {
    service = "route53.amazonaws.com"
  }
}

run "route53_invalid_explicit_region" {
  command = plan

  variables {
    service = "route53.amazonaws.com"
    region  = "ap-northeast-2"
  }

  expect_failures = [aws_cloudwatch_log_resource_policy.this]
}

run "route53_invalid_provider_region" {
  command = plan

  variables {
    service = "route53.amazonaws.com"
  }

  override_data {
    target = data.aws_region.this
    values = { region = "ap-northeast-2" }
  }

  expect_failures = [aws_cloudwatch_log_resource_policy.this]
}
