variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name of the CloudWatch Logs resource policy."
  type        = string
  nullable    = false
}

variable "service" {
  description = "(Required) Specify the identity of the AWS service principal to allow delivering logs to this account. Valid values are `delivery.logs.amazonaws.com`, `es.amazonaws.com`, `events.amazonaws.com`, `route53.amazonaws.com`. Route 53 public DNS query logging requires both the log group and the resource policy in `us-east-1`."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["delivery.logs.amazonaws.com", "es.amazonaws.com", "events.amazonaws.com", "route53.amazonaws.com"], var.service)
    error_message = "Valid values for `service` are `delivery.logs.amazonaws.com`, `es.amazonaws.com`, `events.amazonaws.com`, `route53.amazonaws.com`."
  }
}

variable "statements" {
  description = <<EOF
  (Optional) A list of statements for CloudWatch Logs resource policy. Each item of `statements` as defined below.
    (Required) `log_groups` - A list of log group names or patterns. Exact names grant access to all streams in the group (`:*`). Wildcards and explicit stream selectors are preserved. Use `*` to allow all log groups.
    (Optional) `account_whitelist` - A whitelist of AWS Account IDs making the call to CloudWatch Logs.
    (Optional) `resource_whitelist` - A whitelist of the ARN of AWS resources making the call to CloudWatch Logs.
  EOF
  type        = list(map(set(string)))
  default     = []
  nullable    = false

  validation {
    condition = alltrue([
      for statement in var.statements :
      contains(keys(statement), "log_groups")
    ])
    error_message = "Each item of `statements` must have `log_groups`."
  }

  validation {
    condition = alltrue(flatten([
      for statement in var.statements : [
        for key in keys(statement) :
        contains(["log_groups", "account_whitelist", "resource_whitelist"], key)
      ]
    ]))
    error_message = "Valid keys for each item of `statements` are `log_groups`, `account_whitelist` and `resource_whitelist`."
  }
}
