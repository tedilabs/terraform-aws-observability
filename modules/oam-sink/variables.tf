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
  description = "(Optional) A valid policy JSON document. The resource-based policy defines which source accounts can create or update links to the sink. Cannot be specified with `managed_policy`."
  type        = string
  default     = null

  validation {
    condition     = var.policy == null || var.managed_policy == null
    error_message = "`policy` and `managed_policy` cannot be specified together."
  }
}

variable "managed_policy" {
  description = <<EOF
  (Optional) A configuration for generating the CloudWatch OAM sink policy. Cannot be specified with `policy`. At least one source account, organization or organization path is required. `managed_policy` as defined below.
    (Required) `telemetry_types` - A set of telemetry types that source accounts can share with the monitoring account. At least one telemetry type is required. Valid values are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`.
    (Optional) `allowed_source_accounts` - A list of AWS account IDs allowed to share data with the monitoring account. Defaults to `[]`.
    (Optional) `allowed_source_organizations` - A list of AWS organization IDs whose member accounts can share data with the monitoring account. Defaults to `[]`.
    (Optional) `allowed_source_organization_paths` - A list of organization paths of AWS accounts allowed to share data with the monitoring account. Defaults to `[]`.
  EOF
  type = object({
    telemetry_types                   = set(string)
    allowed_source_accounts           = optional(list(string), [])
    allowed_source_organizations      = optional(list(string), [])
    allowed_source_organization_paths = optional(list(string), [])
  })
  default = null

  validation {
    condition = var.managed_policy == null || (
      var.managed_policy.telemetry_types != null &&
      length(var.managed_policy.telemetry_types) > 0 &&
      alltrue([
        for telemetry_type in var.managed_policy.telemetry_types :
        contains(["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace", "AWS::ApplicationInsights::Application", "AWS::InternetMonitor::Monitor", "AWS::ApplicationSignals::Service", "AWS::ApplicationSignals::ServiceLevelObjective"], telemetry_type)
      ])
    )
    error_message = "At least one telemetry type must be specified in `managed_policy.telemetry_types`. Valid values are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`."
  }

  validation {
    condition = var.managed_policy == null || (
      length(var.managed_policy.allowed_source_accounts) > 0 ||
      length(var.managed_policy.allowed_source_organizations) > 0 ||
      length(var.managed_policy.allowed_source_organization_paths) > 0
    )
    error_message = "At least one of `managed_policy.allowed_source_accounts`, `managed_policy.allowed_source_organizations` or `managed_policy.allowed_source_organization_paths` must be non-empty."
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
