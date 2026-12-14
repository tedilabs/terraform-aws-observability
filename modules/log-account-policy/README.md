# log-account-policy

This module manages one [CloudWatch Logs account policy](https://docs.aws.amazon.com/AmazonCloudWatchLogs/latest/APIReference/API_PutAccountPolicy.html) in a single AWS region.

- `aws_cloudwatch_log_account_policy`

Use `jsonencode` to supply the policy document. Omitting `selection_criteria` applies the policy to all eligible log groups in the region. The [field index example](../../examples/log-account-policy) limits indexing to a log group name prefix.

Changing `name`, `type` or `selection_criteria` replaces the policy. Review the plan before changing the policy's coverage.

For subscription filters, exclude log groups that receive logs from the delivery pipeline to [prevent recursive delivery](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/Subscriptions-recursion-prevention.html).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.52 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.52 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_log_account_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_account_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name of the CloudWatch Logs account policy. The name cannot be empty or start with `aws/`. | `string` | n/a | yes |
| <a name="input_policy"></a> [policy](#input\_policy) | (Required) A valid policy JSON document. When `type` is `TRANSFORMER_POLICY`, the document must be a non-empty array of processors in the order in which they run. For all other policy types, the document must be a JSON object. | `string` | n/a | yes |
| <a name="input_type"></a> [type](#input\_type) | (Required) The type of the CloudWatch Logs account policy. Valid values are `DATA_PROTECTION_POLICY`, `FIELD_INDEX_POLICY`, `METRIC_EXTRACTION_POLICY`, `SUBSCRIPTION_FILTER_POLICY`, `TRANSFORMER_POLICY`. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_selection_criteria"></a> [selection\_criteria](#input\_selection\_criteria) | (Optional) An expression that specifies the log groups or data sources to which the account policy applies. Cannot be specified when `type` is `DATA_PROTECTION_POLICY`. If not provided, the policy applies to all eligible log groups in the region. | `string` | `null` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | The ID of the CloudWatch Logs account policy. |
| <a name="output_name"></a> [name](#output\_name) | The name of the CloudWatch Logs account policy. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the account policy is created. |
| <a name="output_scope"></a> [scope](#output\_scope) | The scope of the CloudWatch Logs account policy. |
| <a name="output_selection_criteria"></a> [selection\_criteria](#output\_selection\_criteria) | The expression that specifies the log groups or data sources to which the account policy applies. |
| <a name="output_type"></a> [type](#output\_type) | The type of the CloudWatch Logs account policy. |
<!-- END_TF_DOCS -->
