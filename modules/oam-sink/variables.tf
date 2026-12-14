variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name of the CloudWatch OAM sink."
  type        = string
  nullable    = false
}

variable "policy" {
  description = "(Optional) A JSON sink policy. Conflicts with `telemetry_types` and the `allowed_source_*` inputs."
  type        = string
  default     = null

  validation {
    condition     = var.policy == null || (!local.has_allowed_sources && length(var.telemetry_types) == 0)
    error_message = "Use either a custom policy or the allowed sources and telemetry types."
  }
}

variable "telemetry_types" {
  description = "(Optional) The telemetry types allowed by the generated sink policy. Required when any source account, organization or organization path is allowed. Valid values are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition = alltrue([
      for telemetry_type in var.telemetry_types :
      contains(["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace", "AWS::ApplicationInsights::Application", "AWS::InternetMonitor::Monitor", "AWS::ApplicationSignals::Service", "AWS::ApplicationSignals::ServiceLevelObjective"], telemetry_type)
    ])
    error_message = "Valid values for `telemetry_types` are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`."
  }

  validation {
    condition     = !local.has_allowed_sources || length(var.telemetry_types) > 0
    error_message = "Provide at least one telemetry type when allowing source accounts, organizations or organization paths."
  }
}

variable "allowed_source_accounts" {
  description = "(Optional) A list of the IDs of AWS accounts that will share data with this monitoring account."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "allowed_source_organizations" {
  description = "(Optional) A list of the organization IDs of AWS accounts that will share data with this monitoring account."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "allowed_source_organization_paths" {
  description = "(Optional) A list of the organization paths of the AWS accounts that will share data with this monitoring account."
  type        = list(string)
  default     = []
  nullable    = false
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
