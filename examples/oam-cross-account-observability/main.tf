provider "aws" {
  alias  = "monitoring"
  region = "us-east-1"
}

provider "aws" {
  alias   = "source"
  profile = var.source_profile
  region  = "us-east-1"
}

data "aws_caller_identity" "monitoring" {
  provider = aws.monitoring
}

data "aws_caller_identity" "source" {
  provider = aws.source

  lifecycle {
    postcondition {
      condition     = self.account_id != data.aws_caller_identity.monitoring.account_id
      error_message = "The AWS account associated with `source_profile` must be different from the monitoring account."
    }
  }
}


###################################################
# CloudWatch OAM Sink
###################################################

locals {
  telemetry_types = ["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace"]
}

module "sink" {
  source = "../../modules/oam-sink"
  # source  = "tedilabs/cloudwatch/aws//modules/oam-sink"
  # version = "~> 0.4.0"

  providers = {
    aws = aws.monitoring
  }

  name = "monitoring"

  managed_policy = {
    telemetry_types         = local.telemetry_types
    allowed_source_accounts = [data.aws_caller_identity.source.account_id]
  }

  tags = {
    "project" = "terraform-aws-cloudwatch-examples"
  }
}


###################################################
# CloudWatch OAM Link
###################################################

module "link" {
  source = "../../modules/oam-link"
  # source  = "tedilabs/cloudwatch/aws//modules/oam-link"
  # version = "~> 0.4.0"

  providers = {
    aws = aws.source
  }

  sink = module.sink.arn
  name = "source"

  account_label   = "$AccountName"
  telemetry_types = local.telemetry_types

  tags = {
    "project" = "terraform-aws-cloudwatch-examples"
  }
}
