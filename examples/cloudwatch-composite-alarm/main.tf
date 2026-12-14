provider "aws" {
  region = "us-east-1"
}


###################################################
# CloudWatch Composite Alarm
###################################################

module "composite_alarm" {
  source = "../../modules/cloudwatch-composite-alarm"

  name = "api-degraded"
  rule = "ALARM(${jsonencode(var.error_alarm_name)}) AND ALARM(${jsonencode(var.latency_alarm_name)})"

  tags = {
    "project" = "terraform-aws-observability-examples"
  }
}
