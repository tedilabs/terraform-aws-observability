variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name used for the OAM link."
  type        = string
  nullable    = false
}

variable "sink" {
  description = "(Required) The ARN of the CloudWatch OAM sink in the monitoring account."
  type        = string
  nullable    = false

  validation {
    condition = try(
      provider::aws::arn_parse(var.sink).service == "oam" &&
      can(regex("^sink/[^/]+$", provider::aws::arn_parse(var.sink).resource)),
      false,
    )
    error_message = "`sink` must be the ARN of an OAM sink in the monitoring account."
  }
}

variable "account_label" {
  description = <<EOF
  (Optional) The label template used to identify the source account in the monitoring account. The template must be between 1 and 64 characters in length and supports the following variables. Defaults to `$AccountName`.
  - `$AccountName` - The name of the source account.
  - `$AccountEmail` - The email address of the source account.
  - `$AccountEmailNoDomain` - The email address of the source account without the domain name.
  EOF
  type        = string
  default     = "$AccountName"
  nullable    = false

  validation {
    condition     = length(var.account_label) >= 1 && length(var.account_label) <= 64
    error_message = "`account_label` must be between 1 and 64 characters in length."
  }
}

variable "telemetry_types" {
  description = "(Required) A set of telemetry types that the source account shares with the monitoring account. At least one telemetry type is required. Valid values are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`."
  type        = set(string)
  nullable    = false

  validation {
    condition = alltrue([
      for telemetry_type in var.telemetry_types :
      contains(["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace", "AWS::ApplicationInsights::Application", "AWS::InternetMonitor::Monitor", "AWS::ApplicationSignals::Service", "AWS::ApplicationSignals::ServiceLevelObjective"], telemetry_type)
    ])
    error_message = "Valid values for `telemetry_types` are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`."
  }

  validation {
    condition     = length(var.telemetry_types) > 0
    error_message = "At least one telemetry type must be specified in `telemetry_types`."
  }
}

variable "log_group_configuration" {
  description = <<EOF
  (Optional) A configuration for sharing log groups with the monitoring account. `log_group_configuration` as defined below.
    (Optional) `filter` - The filter expression that specifies which log groups to share. Only valid when `telemetry_types` includes `AWS::Logs::LogGroup`. Specify `*` to remove an existing filter.
  EOF
  type = object({
    filter = optional(string, "")
  })
  default  = {}
  nullable = false

  validation {
    condition     = var.log_group_configuration.filter == "" || contains(var.telemetry_types, "AWS::Logs::LogGroup")
    error_message = "`log_group_configuration.filter` is only valid when `telemetry_types` includes `AWS::Logs::LogGroup`."
  }
}

variable "metric_configuration" {
  description = <<EOF
  (Optional) A configuration for sharing metrics with the monitoring account. `metric_configuration` as defined below.
    (Optional) `filter` - The filter expression that specifies which metric namespaces to share. Only valid when `telemetry_types` includes `AWS::CloudWatch::Metric`. Specify `*` to remove an existing filter.
  EOF
  type = object({
    filter = optional(string, "")
  })
  default  = {}
  nullable = false

  validation {
    condition     = var.metric_configuration.filter == "" || contains(var.telemetry_types, "AWS::CloudWatch::Metric")
    error_message = "`metric_configuration.filter` is only valid when `telemetry_types` includes `AWS::CloudWatch::Metric`."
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
