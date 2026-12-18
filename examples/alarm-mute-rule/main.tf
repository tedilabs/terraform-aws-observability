provider "aws" {
  region = "ap-northeast-2"
}


###################################################
# CloudWatch Alarm Mute Rule
###################################################

module "alarm_mute_rule" {
  source = "../../modules/alarm-mute-rule"

  name        = "weekly-maintenance"
  description = "Mute alarm actions during weekly maintenance on Sundays from 02:00 to 03:00 in Seoul."

  schedule = {
    expression = "cron(0 2 * * SUN)"
    duration   = "PT1H"
    timezone   = "Asia/Seoul"
  }

  alarm_names = [var.alarm_name]

  tags = {
    "project" = "terraform-aws-cloudwatch-examples"
  }
}
