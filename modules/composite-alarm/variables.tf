variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name for the CloudWatch composite alarm. This name must be unique within the region."
  type        = string
  nullable    = false
}

variable "description" {
  description = "(Optional) The description for the CloudWatch composite alarm."
  type        = string
  default     = "Managed by Terraform."
  nullable    = false
}

variable "rule" {
  description = <<EOF
  (Required) A CloudWatch rule that combines the states of existing alarms. Reference each alarm by name or ARN with `ALARM`, `OK`, or `INSUFFICIENT_DATA`. Combine conditions with `AND`, `OR`, `NOT`, and parentheses. For example, `ALARM("api-errors") AND NOT ALARM("maintenance")`. The constants `TRUE` and `FALSE` are also valid.
  EOF
  type        = string
  nullable    = false
}

variable "actions_enabled" {
  description = "(Optional) Whether to run actions when the composite alarm changes state. Defaults to `true`."
  type        = bool
  default     = true
  nullable    = false
}

variable "actions_on_ok" {
  description = "(Optional) The set of actions to execute when this alarm transitions to an `OK` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed."
  type        = set(string)
  default     = []
  nullable    = false
}

variable "actions_on_alarm" {
  description = "(Optional) The set of actions to execute when this alarm transitions to the `ALARM` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed."
  type        = set(string)
  default     = []
  nullable    = false
}

variable "actions_on_insufficient_data" {
  description = "(Optional) The set of actions to execute when this alarm transitions to the `INSUFFICIENT_DATA` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed."
  type        = set(string)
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
