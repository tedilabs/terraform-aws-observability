# cloudwatch-composite-alarm

This module creates a CloudWatch composite alarm that evaluates the states of existing alarms.

- `aws_cloudwatch_composite_alarm`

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
| [aws_cloudwatch_composite_alarm.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_composite_alarm) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name for the CloudWatch composite alarm. This name must be unique within the region. | `string` | n/a | yes |
| <a name="input_rule"></a> [rule](#input\_rule) | (Required) A CloudWatch rule that combines the states of existing alarms. Reference each alarm by name or ARN with `ALARM`, `OK`, or `INSUFFICIENT_DATA`. Combine conditions with `AND`, `OR`, `NOT`, and parentheses. For example, `ALARM("api-errors") AND NOT ALARM("maintenance")`. The constants `TRUE` and `FALSE` are also valid. | `string` | n/a | yes |
| <a name="input_actions_enabled"></a> [actions\_enabled](#input\_actions\_enabled) | (Optional) Whether to run actions when the composite alarm changes state. Defaults to `true`. | `bool` | `true` | no |
| <a name="input_actions_on_alarm"></a> [actions\_on\_alarm](#input\_actions\_on\_alarm) | (Optional) The set of actions to execute when this alarm transitions to the `ALARM` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed. | `set(string)` | `[]` | no |
| <a name="input_actions_on_insufficient_data"></a> [actions\_on\_insufficient\_data](#input\_actions\_on\_insufficient\_data) | (Optional) The set of actions to execute when this alarm transitions to the `INSUFFICIENT_DATA` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed. | `set(string)` | `[]` | no |
| <a name="input_actions_on_ok"></a> [actions\_on\_ok](#input\_actions\_on\_ok) | (Optional) The set of actions to execute when this alarm transitions to an `OK` state from any other state. Each action is specified as an ARN. Up to 5 actions are allowed. | `set(string)` | `[]` | no |
| <a name="input_description"></a> [description](#input\_description) | (Optional) The description for the CloudWatch composite alarm. | `string` | `"Managed by Terraform."` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_actions_enabled"></a> [actions\_enabled](#output\_actions\_enabled) | Whether actions are enabled for the composite alarm. |
| <a name="output_actions_on_alarm"></a> [actions\_on\_alarm](#output\_actions\_on\_alarm) | The set of actions to execute when this alarm transitions to an `ALARM` state from any other state. |
| <a name="output_actions_on_insufficient_data"></a> [actions\_on\_insufficient\_data](#output\_actions\_on\_insufficient\_data) | The set of actions to execute when this alarm transitions to an `INSUFFICIENT_DATA` state from any other state. |
| <a name="output_actions_on_ok"></a> [actions\_on\_ok](#output\_actions\_on\_ok) | The set of actions to execute when this alarm transitions to an `OK` state from any other state. |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the CloudWatch composite alarm. |
| <a name="output_description"></a> [description](#output\_description) | The description for the CloudWatch composite alarm. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the CloudWatch composite alarm, which is equivalent to its `name`. |
| <a name="output_name"></a> [name](#output\_name) | The name for the CloudWatch composite alarm. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the composite alarm is created. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_rule"></a> [rule](#output\_rule) | The expression that specifies which other alarms are to be evaluated to determine this composite alarm's state. |
<!-- END_TF_DOCS -->
