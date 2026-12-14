variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name of the CloudWatch Logs account policy. The name cannot be empty or start with `aws/`."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.name) != "" && !startswith(var.name, "aws/")
    error_message = "`name` must not be empty or start with `aws/`."
  }
}

variable "type" {
  description = "(Required) The type of the CloudWatch Logs account policy. Valid values are `DATA_PROTECTION_POLICY`, `FIELD_INDEX_POLICY`, `METRIC_EXTRACTION_POLICY`, `SUBSCRIPTION_FILTER_POLICY`, `TRANSFORMER_POLICY`."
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
    error_message = "Valid values for `type` are `DATA_PROTECTION_POLICY`, `FIELD_INDEX_POLICY`, `METRIC_EXTRACTION_POLICY`, `SUBSCRIPTION_FILTER_POLICY`, `TRANSFORMER_POLICY`."
  }
}

variable "policy" {
  description = "(Required) A valid policy JSON document. When `type` is `TRANSFORMER_POLICY`, the document must be a non-empty array of processors in the order in which they run. For all other policy types, the document must be a JSON object."
  type        = string
  nullable    = false

  validation {
    condition = (var.type == "TRANSFORMER_POLICY"
      ? can(jsondecode(var.policy)[0])
      : can(keys(jsondecode(var.policy)))
    )
    error_message = "`policy` must be a non-empty JSON array when `type` is `TRANSFORMER_POLICY` and a JSON object for all other policy types."
  }
}

variable "selection_criteria" {
  description = "(Optional) An expression that specifies the log groups or data sources to which the account policy applies. Cannot be specified when `type` is `DATA_PROTECTION_POLICY`. If not provided, the policy applies to all eligible log groups in the region."
  type        = string
  default     = null

  validation {
    condition = var.selection_criteria == null || (
      var.type != "DATA_PROTECTION_POLICY" && trimspace(var.selection_criteria) != ""
    )
    error_message = "`selection_criteria` must be a non-empty expression if specified. It cannot be specified when `type` is `DATA_PROTECTION_POLICY`."
  }
}
