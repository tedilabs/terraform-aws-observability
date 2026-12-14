provider "aws" {
  region = "us-east-1"
}


###################################################
# Log Group for CloudWatch Logs
###################################################

module "log_group" {
  source = "../../modules/log-group"
  # source  = "tedilabs/cloudwatch/aws//modules/log-group"
  # version = "~> 0.4.0"

  name = "/tedilabs/test"

  streams = [
    "test-stream-1",
    "test-stream-2",
  ]

  tags = {
    "project" = "terraform-aws-cloudwatch-examples"
  }
}
