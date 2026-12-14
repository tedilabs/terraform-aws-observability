# oam-link

This module links a source account to a monitoring account in the same AWS Region.

- `aws_oam_link`

Pass the monitoring account's sink ARN as `sink`. The sink policy must allow the requested `telemetry_types` before the link is created.

The `sink.id` output contains the sink ID. Earlier versions returned the ARN in this field. Use `sink.arn` when you need the full ARN.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.74 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.74 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | tedilabs/misc/aws//modules/resource-group | ~> 0.13.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_oam_link.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/oam_link) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name used for the OAM link. | `string` | n/a | yes |
| <a name="input_sink"></a> [sink](#input\_sink) | (Required) The ARN of the CloudWatch OAM sink in the monitoring account. | `string` | n/a | yes |
| <a name="input_telemetry_types"></a> [telemetry\_types](#input\_telemetry\_types) | (Required) A set of telemetry types that the source account shares with the monitoring account. At least one telemetry type is required. Valid values are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`. | `set(string)` | n/a | yes |
| <a name="input_account_label"></a> [account\_label](#input\_account\_label) | (Optional) The label template used to identify the source account in the monitoring account. The template must be between 1 and 64 characters in length and supports the following variables. Defaults to `$AccountName`.<br/>  - `$AccountName` - The name of the source account.<br/>  - `$AccountEmail` - The email address of the source account.<br/>  - `$AccountEmailNoDomain` - The email address of the source account without the domain name. | `string` | `"$AccountName"` | no |
| <a name="input_log_group_configuration"></a> [log\_group\_configuration](#input\_log\_group\_configuration) | (Optional) A configuration for sharing log groups with the monitoring account. `log_group_configuration` as defined below.<br/>    (Optional) `filter` - The filter expression that specifies which log groups to share. Only valid when `telemetry_types` includes `AWS::Logs::LogGroup`. Specify `*` to remove an existing filter. | <pre>object({<br/>    filter = optional(string, "")<br/>  })</pre> | `{}` | no |
| <a name="input_metric_configuration"></a> [metric\_configuration](#input\_metric\_configuration) | (Optional) A configuration for sharing metrics with the monitoring account. `metric_configuration` as defined below.<br/>    (Optional) `filter` - The filter expression that specifies which metric namespaces to share. Only valid when `telemetry_types` includes `AWS::CloudWatch::Metric`. Specify `*` to remove an existing filter. | <pre>object({<br/>    filter = optional(string, "")<br/>  })</pre> | `{}` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_account_label"></a> [account\_label](#output\_account\_label) | The label of the source account after resolving the template variables. |
| <a name="output_account_label_template"></a> [account\_label\_template](#output\_account\_label\_template) | The label template used to identify the source account in the monitoring account. |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the CloudWatch OAM link. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the CloudWatch OAM link. |
| <a name="output_log_group_configuration"></a> [log\_group\_configuration](#output\_log\_group\_configuration) | The configuration for sharing log groups with the monitoring account.<br/>    `filter` - The filter expression that specifies which log groups to share. The value is `""` if no filter is configured. |
| <a name="output_metric_configuration"></a> [metric\_configuration](#output\_metric\_configuration) | The configuration for sharing metrics with the monitoring account.<br/>    `filter` - The filter expression that specifies which metric namespaces to share. The value is `""` if no filter is configured. |
| <a name="output_name"></a> [name](#output\_name) | The name used for the OAM link. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the CloudWatch OAM link is created. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_sink"></a> [sink](#output\_sink) | The CloudWatch OAM sink associated with the link.<br/>    `id` - The ID of the sink.<br/>    `arn` - The ARN of the sink. |
| <a name="output_telemetry_types"></a> [telemetry\_types](#output\_telemetry\_types) | A set of telemetry types that the source account shares with the monitoring account. |
<!-- END_TF_DOCS -->
