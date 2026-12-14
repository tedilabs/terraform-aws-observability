variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name for the CloudWatch metric alarm. This name must be unique within the region."
  type        = string
  nullable    = false
}

variable "description" {
  description = "(Optional) The description for the CloudWatch metric alarm."
  type        = string
  default     = "Managed by Terraform."
  nullable    = false
}

variable "metric" {
  description = <<EOF
  (Required) The single CloudWatch metric to monitor.
    (Required) `namespace` - The metric namespace.
    (Required) `name` - The metric name.
    (Optional) `dimensions` - The dimension names and values that identify the metric.
    (Required) `statistic` - One of `SampleCount`, `Average`, `Sum`, `Minimum`, `Maximum`, or a percentile such as `p99`.
    (Optional) `unit` - The unit of the published metric data.
    (Required) `period` - The length of each aggregation period in seconds.
  EOF
  type = object({
    namespace  = string
    name       = string
    dimensions = optional(map(string), {})

    statistic = string
    unit      = optional(string)
    period    = number
  })
  nullable = false
}

variable "evaluation" {
  description = <<EOF
  (Required) How CloudWatch evaluates the metric against a static threshold.
    (Required) `operator` - One of `GreaterThanOrEqualToThreshold`, `GreaterThanThreshold`, `LessThanThreshold`, or `LessThanOrEqualToThreshold`.
    (Required) `threshold` - The threshold to compare with the metric statistic.
      (Optional) `type` - Only `STATIC` is supported. Defaults to `STATIC`.
      (Required) `value` - The numeric threshold.
    (Optional) `period` - The number of data points to evaluate. Defaults to `1`.
    (Optional) `violation_limit` - The number of breaching data points needed to trigger the alarm. Must be between `1` and `period`. Defaults to `1`.
    (Optional) `missing_data_treatment` - Use `MISSING` (default) for missing data, `IGNORE` to retain the current state, `VIOLATION` to count it as breaching, or `NO_VIOLATION` to count it as non-breaching.
    (Optional) `low_sample_percentile_treatment` - For percentiles with too few samples, use `EVALUATE` (default) to evaluate the alarm or `IGNORE` to retain the current state.
  EOF
  type = object({
    operator = string
    threshold = object({
      type  = optional(string, "STATIC")
      value = optional(number)
    })

    period          = optional(number, 1)
    violation_limit = optional(number, 1)

    missing_data_treatment          = optional(string, "MISSING")
    low_sample_percentile_treatment = optional(string, "EVALUATE")
  })
  nullable = false

  validation {
    condition = (
      var.evaluation.threshold != null &&
      var.evaluation.threshold.type == "STATIC" &&
      var.evaluation.threshold.value != null
    )
    error_message = "Provide a STATIC threshold with a numeric value. This module does not support anomaly detection."
  }

  validation {
    condition     = contains(["GreaterThanOrEqualToThreshold", "GreaterThanThreshold", "LessThanThreshold", "LessThanOrEqualToThreshold"], var.evaluation.operator)
    error_message = "Use GreaterThanOrEqualToThreshold, GreaterThanThreshold, LessThanThreshold, or LessThanOrEqualToThreshold for a static threshold."
  }

  validation {
    condition     = var.evaluation.violation_limit >= 1 && var.evaluation.violation_limit <= var.evaluation.period
    error_message = "The violation limit must be between 1 and the number of evaluation periods."
  }

  validation {
    condition     = contains(["MISSING", "IGNORE", "VIOLATION", "NO_VIOLATION"], var.evaluation.missing_data_treatment)
    error_message = "Valid values for `missing_data_treatment` of `evaluation` are `MISSING`, `IGNORE`, `VIOLATION`, `NO_VIOLATION`."
  }

  validation {
    condition     = contains(["EVALUATE", "IGNORE"], var.evaluation.low_sample_percentile_treatment)
    error_message = "Valid values for `low_sample_percentile_treatment` of `evaluation` are `EVALUATE` and `IGNORE`."
  }
}

variable "trigger" {
  description = <<EOF
  (Optional) A configuration of the CloudWatch alarm state trigger. `trigger` as defined below.
    (Optional) `enabled` - Indicate whether actions should be executed during any changes to the alarm state of the metric alarm. Defaults to `true`.
    (Optional) `actions_on_ok` - The set of actions to execute when this alarm transitions to an `OK` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed.
    (Optional) `actions_on_alarm` - The set of actions to execute when this alarm transitions to the `ALARM` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed.
    (Optional) `actions_on_insufficient_data` - The set of actions to execute when this alarm transitions to the `INSUFFICIENT_DATA` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed.
  EOF
  type = object({
    enabled                      = optional(bool, true)
    actions_on_ok                = optional(set(string), [])
    actions_on_alarm             = optional(set(string), [])
    actions_on_insufficient_data = optional(set(string), [])
  })
  default  = {}
  nullable = false
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "module_tags_enabled" {
  description = "(Optional) Whether to create AWS Resource Tags for the module information."
  type        = bool
  default     = true
  nullable    = false
}


###################################################
# Resource Group
###################################################

variable "resource_group" {
  description = <<EOF
  (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.
    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.
    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.
    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`.
  EOF
  type = object({
    enabled     = optional(bool, true)
    name        = optional(string, "")
    description = optional(string, "Managed by Terraform.")
  })
  default  = {}
  nullable = false
}
