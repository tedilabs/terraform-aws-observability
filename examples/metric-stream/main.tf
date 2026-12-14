provider "aws" {
  region = "us-east-1"
}


###################################################
# CloudWatch Metric Stream
###################################################

module "metric_stream" {
  source = "../../modules/metric-stream"

  name                     = "application-metrics"
  firehose_delivery_stream = var.firehose_delivery_stream
  service_role             = var.service_role
  output_format            = "json"

  include_filters = {
    "AWS/Lambda" = ["Duration", "Errors", "Invocations"]
    "AWS/SQS"    = []
  }

  statistics_configurations = [
    {
      additional_statistics = ["p95", "p99"]
      include_metrics = [
        {
          namespace = "AWS/Lambda"
          name      = "Duration"
        },
      ]
    },
  ]

  tags = {
    "project" = "terraform-aws-cloudwatch-examples"
  }
}
