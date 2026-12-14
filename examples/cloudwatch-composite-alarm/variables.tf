variable "error_alarm_name" {
  description = "The name of an existing error rate alarm in us-east-1."
  type        = string
  nullable    = false
}

variable "latency_alarm_name" {
  description = "The name of an existing latency alarm in us-east-1."
  type        = string
  nullable    = false
}
