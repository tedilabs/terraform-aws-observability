variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "name" {
  description = "(Required) The name for the CloudWatch metric stream. The name must be unique within the region, be between 1 and 255 characters in length, and contain only letters, numbers, hyphens, and underscores."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9_-]{1,255}$", var.name))
    error_message = "`name` must be between 1 and 255 characters in length and can contain only letters, numbers, hyphens, and underscores."
  }
}

variable "firehose_delivery_stream" {
  description = "(Required) The ARN of the Amazon Data Firehose delivery stream to which CloudWatch sends the metrics. The delivery stream must be in the same account and region as the metric stream."
  type        = string
  nullable    = false

  validation {
    condition = try(
      provider::aws::arn_parse(var.firehose_delivery_stream).service == "firehose" &&
      can(regex("^deliverystream/[^/]+$", provider::aws::arn_parse(var.firehose_delivery_stream).resource)),
      false,
    )
    error_message = "`firehose_delivery_stream` must be the ARN of an Amazon Data Firehose delivery stream."
  }
}

variable "service_role" {
  description = "(Required) The ARN of the IAM role that CloudWatch assumes to write metrics to the Firehose delivery stream. The role must be in the same account as the metric stream."
  type        = string
  nullable    = false

  validation {
    condition = try(
      provider::aws::arn_parse(var.service_role).service == "iam" &&
      can(regex("^role/(.*/)?[^/]+$", provider::aws::arn_parse(var.service_role).resource)),
      false,
    )
    error_message = "`service_role` must be the ARN of an IAM role."
  }
}

variable "output_format" {
  description = "(Optional) The output format of the metric stream. Valid values are `json`, `opentelemetry0.7`, `opentelemetry1.0`. Defaults to `json`."
  type        = string
  default     = "json"
  nullable    = false

  validation {
    condition     = contains(["json", "opentelemetry0.7", "opentelemetry1.0"], var.output_format)
    error_message = "Valid values for `output_format` are `json`, `opentelemetry0.7`, `opentelemetry1.0`."
  }
}

variable "linked_accounts_metrics_enabled" {
  description = "(Optional) Whether to include metrics from linked source accounts when the metric stream is in a monitoring account. Defaults to `false`."
  type        = bool
  default     = false
  nullable    = false
}

variable "include_filters" {
  description = "(Optional) A map of metric namespaces to sets of metric names to include in the metric stream. An empty set includes all metrics in the namespace. Conflicts with `exclude_filters`."
  type        = map(set(string))
  default     = {}
  nullable    = false

  validation {
    condition     = length(var.include_filters) + length(flatten(values(var.include_filters))) <= 1000
    error_message = "`include_filters` can contain up to 1,000 namespace and metric names in total."
  }
}

variable "exclude_filters" {
  description = "(Optional) A map of metric namespaces to sets of metric names to exclude from the metric stream. An empty set excludes all metrics in the namespace. Conflicts with `include_filters`."
  type        = map(set(string))
  default     = {}
  nullable    = false

  validation {
    condition     = length(var.exclude_filters) == 0 || length(var.include_filters) == 0
    error_message = "`exclude_filters` cannot be specified with `include_filters`."
  }

  validation {
    condition     = length(var.exclude_filters) + length(flatten(values(var.exclude_filters))) <= 1000
    error_message = "`exclude_filters` can contain up to 1,000 namespace and metric names in total."
  }
}

variable "statistics_configurations" {
  description = <<EOF
  (Optional) A set of up to 100 configurations for additional statistics to include in the metric stream. Each configuration is defined below.
    (Required) `additional_statistics` - A set of 1 to 20 additional statistics to stream for the selected metrics. Only percentiles, such as `p95` and `p99`, are supported for OpenTelemetry output formats.
    (Required) `include_metrics` - A set of 1 to 100 metrics for which to stream the additional statistics. Each metric is defined below.
      (Required) `namespace` - The metric namespace.
      (Required) `name` - The metric name.
  EOF
  type = set(object({
    additional_statistics = set(string)
    include_metrics = set(object({
      namespace = string
      name      = string
    }))
  }))
  default  = []
  nullable = false

  validation {
    condition     = length(var.statistics_configurations) <= 100
    error_message = "`statistics_configurations` can contain up to 100 configurations."
  }

  validation {
    condition = alltrue([
      for configuration in var.statistics_configurations :
      length(configuration.additional_statistics) >= 1 && length(configuration.additional_statistics) <= 20
    ])
    error_message = "`statistics_configurations.additional_statistics` must contain between 1 and 20 statistics."
  }

  validation {
    condition = alltrue([
      for configuration in var.statistics_configurations :
      length(configuration.include_metrics) >= 1 && length(configuration.include_metrics) <= 100
    ])
    error_message = "`statistics_configurations.include_metrics` must contain between 1 and 100 metrics."
  }

  validation {
    condition = var.output_format == "json" || alltrue([
      for configuration in var.statistics_configurations : alltrue([
        for statistic in configuration.additional_statistics : can(regex("^p[0-9]+([.][0-9]+)?$", statistic))
      ])
    ])
    error_message = "`statistics_configurations.additional_statistics` can contain only percentiles when `output_format` is `opentelemetry0.7` or `opentelemetry1.0`."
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
