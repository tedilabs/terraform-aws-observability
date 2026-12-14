# cloudwatch-metric-alarm

This module compares a single CloudWatch metric against a static threshold. It supports standard statistics and percentiles.

- `aws_cloudwatch_metric_alarm`

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.12 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.12 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | tedilabs/misc/aws//modules/resource-group | ~> 0.13.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_metric_alarm.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_evaluation"></a> [evaluation](#input\_evaluation) | (Required) How CloudWatch evaluates the metric against a static threshold.<br/>    (Required) `operator` - One of `GreaterThanOrEqualToThreshold`, `GreaterThanThreshold`, `LessThanThreshold`, or `LessThanOrEqualToThreshold`.<br/>    (Required) `threshold` - The threshold to compare with the metric statistic.<br/>      (Optional) `type` - Only `STATIC` is supported. Defaults to `STATIC`.<br/>      (Required) `value` - The numeric threshold.<br/>    (Optional) `period` - The number of data points to evaluate. Defaults to `1`.<br/>    (Optional) `violation_limit` - The number of breaching data points needed to trigger the alarm. Must be between `1` and `period`. Defaults to `1`.<br/>    (Optional) `missing_data_treatment` - Use `MISSING` (default) for missing data, `IGNORE` to retain the current state, `VIOLATION` to count it as breaching, or `NO_VIOLATION` to count it as non-breaching.<br/>    (Optional) `low_sample_percentile_treatment` - For percentiles with too few samples, use `EVALUATE` (default) to evaluate the alarm or `IGNORE` to retain the current state. | <pre>object({<br/>    operator = string<br/>    threshold = object({<br/>      type  = optional(string, "STATIC")<br/>      value = optional(number)<br/>    })<br/><br/>    period          = optional(number, 1)<br/>    violation_limit = optional(number, 1)<br/><br/>    missing_data_treatment          = optional(string, "MISSING")<br/>    low_sample_percentile_treatment = optional(string, "EVALUATE")<br/>  })</pre> | n/a | yes |
| <a name="input_metric"></a> [metric](#input\_metric) | (Required) The single CloudWatch metric to monitor.<br/>    (Required) `namespace` - The metric namespace.<br/>    (Required) `name` - The metric name.<br/>    (Optional) `dimensions` - The dimension names and values that identify the metric.<br/>    (Required) `statistic` - One of `SampleCount`, `Average`, `Sum`, `Minimum`, `Maximum`, or a percentile such as `p99`.<br/>    (Optional) `unit` - The unit of the published metric data.<br/>    (Required) `period` - The length of each aggregation period in seconds. | <pre>object({<br/>    namespace  = string<br/>    name       = string<br/>    dimensions = optional(map(string), {})<br/><br/>    statistic = string<br/>    unit      = optional(string)<br/>    period    = number<br/>  })</pre> | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name for the CloudWatch metric alarm. This name must be unique within the region. | `string` | n/a | yes |
| <a name="input_description"></a> [description](#input\_description) | (Optional) The description for the CloudWatch metric alarm. | `string` | `"Managed by Terraform."` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |
| <a name="input_trigger"></a> [trigger](#input\_trigger) | (Optional) A configuration of the CloudWatch alarm state trigger. `trigger` as defined below.<br/>    (Optional) `enabled` - Indicate whether actions should be executed during any changes to the alarm state of the metric alarm. Defaults to `true`.<br/>    (Optional) `actions_on_ok` - The set of actions to execute when this alarm transitions to an `OK` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed.<br/>    (Optional) `actions_on_alarm` - The set of actions to execute when this alarm transitions to the `ALARM` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed.<br/>    (Optional) `actions_on_insufficient_data` - The set of actions to execute when this alarm transitions to the `INSUFFICIENT_DATA` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed. | <pre>object({<br/>    enabled                      = optional(bool, true)<br/>    actions_on_ok                = optional(set(string), [])<br/>    actions_on_alarm             = optional(set(string), [])<br/>    actions_on_insufficient_data = optional(set(string), [])<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the CloudWatch metric alarm. |
| <a name="output_description"></a> [description](#output\_description) | The description for the CloudWatch metric alarm. |
| <a name="output_evaluation"></a> [evaluation](#output\_evaluation) | The configuration of the CloudWatch alarm state evaluation.<br/>    `operator` - The arithmetic operation to use when comparing the specified metric and threshold.<br/>    `threshold` - The configuration for the threshold to compare with the metric statistic.<br/><br/>    `period` - The number of datapoints over which data is compared to the specified threshold.<br/>    `violation_limit` - The number of datapoints that must be violating to trigger the alarm.<br/><br/>    `missing_data_treatment` - How this alarm is to handle missing data points.<br/>    `low_sample_percentile_treatment` - How to treat percentiles with low samples. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the CloudWatch metric alarm, which is equivalent to its `name`. |
| <a name="output_metric"></a> [metric](#output\_metric) | The metric monitored by the CloudWatch alarm.<br/>    `namespace` - The namespace for the metric associated with the alarm.<br/>    `name` - The name for the metric associated with the alarm.<br/>    `dimensions` - The dimensions for the metric associated with the alarm.<br/><br/>    `statistic` - The statistic for the metric associated with the alarm.<br/>    `unit` - The unit of measure for the statistic.<br/>    `period` - The length, in seconds, used each time the metric is evaluated. |
| <a name="output_name"></a> [name](#output\_name) | The name for the CloudWatch metric alarm. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the metric alarm is created. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_trigger"></a> [trigger](#output\_trigger) | The configuration of the CloudWatch alarm state trigger.<br/>    `enabled` - Indicate whether actions should be executed during any changes to the alarm state of the metric alarm.<br/>    `actions_on_ok` - The set of actions to execute when this alarm transitions to an `OK` state from any other state.<br/>    `actions_on_alarm` - The set of actions to execute when this alarm transitions to an `ALARM` state from any other state.<br/>    `actions_on_insufficient_data` - The set of actions to execute when this alarm transitions to an `INSUFFICIENT_DATA` state from any other state. |
<!-- END_TF_DOCS -->
