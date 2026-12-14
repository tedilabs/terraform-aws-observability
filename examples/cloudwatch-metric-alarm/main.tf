provider "aws" {
  region = "us-east-1"
}


###################################################
# CloudWatch Metric Alarm
###################################################

module "metric_alarm" {
  source = "../../modules/cloudwatch-metric-alarm"

  name = "lambda-errors"

  metric = {
    namespace = "AWS/Lambda"
    name      = "Errors"
    statistic = "Sum"
    period    = 60
  }

  evaluation = {
    operator = "GreaterThanOrEqualToThreshold"
    threshold = {
      value = 5
    }

    period                 = 3
    violation_limit        = 2
    missing_data_treatment = "NO_VIOLATION"
  }

  tags = {
    "project" = "terraform-aws-observability-examples"
  }
}
