variable "firehose_delivery_stream" {
  description = "(Required) The ARN of an existing Amazon Data Firehose delivery stream in us-east-1."
  type        = string
  nullable    = false
}

variable "service_role" {
  description = "(Required) The ARN of the IAM role that CloudWatch assumes to write metrics to the Firehose delivery stream."
  type        = string
  nullable    = false
}
