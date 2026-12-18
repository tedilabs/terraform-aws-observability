variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name for the CloudWatch alarm mute rule. This name must be unique within the region."
  type        = string
  nullable    = false
}

variable "description" {
  description = "(Optional) The description for the CloudWatch alarm mute rule."
  type        = string
  default     = "Managed by Terraform."
  nullable    = false
}

variable "schedule" {
  description = <<EOF
  (Required) A configuration of the schedule for the CloudWatch alarm mute rule. `schedule` as defined below.
    (Required) `expression` - The schedule expression for the mute window. Specify a five-field `cron()` expression for recurring windows or an `at()` expression for a one-time window. For example, `cron(0 2 * * SUN)` or `at(2030-01-01T02:00)`.
    (Required) `duration` - The duration of each mute window in ISO 8601 format. The duration must be between 1 minute (`PT1M`) and 15 days (`P15D`).
    (Optional) `timezone` - The time zone used to evaluate the schedule expression. For example, `Asia/Seoul`. Defaults to `UTC`.
    (Optional) `start_date` - The date and time when the rule takes effect, in RFC 3339 format with seconds set to `00`. Only valid for `cron()` expressions.
    (Optional) `expire_date` - The date and time when the rule expires, in RFC 3339 format with seconds set to `00`. Only valid for `cron()` expressions.
  EOF
  type = object({
    expression  = string
    duration    = string
    timezone    = optional(string, "UTC")
    start_date  = optional(string)
    expire_date = optional(string)
  })
  nullable = false

  validation {
    condition = (
      can(regex("^cron\\(\\S+(\\s+\\S+){4}\\)$", var.schedule.expression)) ||
      can(regex("^at\\(\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}(:\\d{2})?\\)$", var.schedule.expression))
    )
    error_message = "`schedule.expression` must be a five-field `cron()` expression or an `at()` expression."
  }

  validation {
    condition = (
      can(regex("^P(\\d+D)?(T(\\d+H)?(\\d+M)?(\\d+S)?)?$", var.schedule.duration)) &&
      !endswith(var.schedule.duration, "T")
    )
    error_message = "`schedule.duration` must be an ISO 8601 duration, such as `PT1H` or `P2DT12H`."
  }

  validation {
    condition     = (var.schedule.start_date == null && var.schedule.expire_date == null) || startswith(var.schedule.expression, "cron(")
    error_message = "`schedule.start_date` and `schedule.expire_date` are only valid for `cron()` expressions."
  }

  validation {
    condition     = var.schedule.start_date == null || var.schedule.expire_date == null || try(timecmp(var.schedule.start_date, var.schedule.expire_date) < 0, false)
    error_message = "`schedule.expire_date` must be later than `schedule.start_date`."
  }
}

variable "alarm_names" {
  description = "(Optional) A set of CloudWatch metric or composite alarm names. The rule mutes all actions for these alarms. The alarms must be in the same account and region as the alarm mute rule. Up to 100 alarms are allowed."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition     = length(var.alarm_names) <= 100
    error_message = "A maximum of 100 alarm names can be specified in `alarm_names`."
  }

  validation {
    condition = alltrue([
      for name in var.alarm_names :
      try(length(name) >= 1 && length(name) <= 255 && !can(provider::aws::arn_parse(name)), false)
    ])
    error_message = "Each value in `alarm_names` must be an alarm name between 1 and 255 characters in length. Alarm ARNs are not supported."
  }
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
