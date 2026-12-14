variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name of the CloudWatch Logs account policy. The name cannot start with `aws/`."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.name) != "" && !startswith(var.name, "aws/")
    error_message = "Provide a non-empty policy name that does not start with `aws/`."
  }
}

variable "type" {
  description = "(Required) The type of account policy. Valid values are `DATA_PROTECTION_POLICY`, `FIELD_INDEX_POLICY`, `METRIC_EXTRACTION_POLICY`, `SUBSCRIPTION_FILTER_POLICY` and `TRANSFORMER_POLICY`."
  type        = string
  nullable    = false

  validation {
    condition = contains([
      "DATA_PROTECTION_POLICY",
      "FIELD_INDEX_POLICY",
      "METRIC_EXTRACTION_POLICY",
      "SUBSCRIPTION_FILTER_POLICY",
      "TRANSFORMER_POLICY",
    ], var.type)
    error_message = "Use a supported CloudWatch Logs account policy type."
  }
}

variable "policy" {
  description = "(Required) The JSON policy document. Use an ordered array of processors for a transformer policy and an object for all other policy types."
  type        = string
  nullable    = false

  validation {
    condition = (var.type == "TRANSFORMER_POLICY"
      ? can(jsondecode(var.policy)[0])
      : can(keys(jsondecode(var.policy)))
    )
    error_message = "Provide a non-empty JSON array for a transformer policy or a JSON object for other policy types."
  }
}

variable "selection_criteria" {
  description = "(Optional) The CloudWatch Logs expression that limits the policy to specific log groups or data sources. Omit it to apply the policy across the region. Data protection policies do not support selection criteria."
  type        = string
  default     = null

  validation {
    condition = var.selection_criteria == null || (
      var.type != "DATA_PROTECTION_POLICY" && trimspace(var.selection_criteria) != ""
    )
    error_message = "Omit `selection_criteria` for data protection policies and use a non-empty expression when filtering other policies."
  }
}
