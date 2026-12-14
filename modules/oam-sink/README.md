# oam-sink

This module creates a sink in a monitoring account for CloudWatch cross-account observability.

- `aws_oam_sink`
- `aws_oam_sink_policy` (optional)

Set `policy` to a complete JSON policy document or use `managed_policy` to generate a policy from telemetry types and allowed sources. These inputs are mutually exclusive. Omit both to create a sink without a policy. Links that reference this module's `arn` wait for the policy.

```hcl
managed_policy = {
  telemetry_types         = ["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup"]
  allowed_source_accounts = ["111122223333"]
}
```

When upgrading, move the top-level `telemetry_types` and `allowed_source_*` arguments into `managed_policy`. The module no longer exports the policy or its inputs. The [cross-account example](../../examples/oam-cross-account-observability) shares a local value between the sink and link.

Removing the policy resource from Terraform does not revoke access in AWS. To revoke access while keeping the sink, apply a replacement policy that removes the grants before you stop managing the policy.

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
| [aws_oam_sink.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/oam_sink) | resource |
| [aws_oam_sink_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/oam_sink_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name of the CloudWatch OAM sink. | `string` | n/a | yes |
| <a name="input_managed_policy"></a> [managed\_policy](#input\_managed\_policy) | (Optional) A configuration for generating the CloudWatch OAM sink policy. Cannot be specified with `policy`. At least one source account, organization or organization path is required. `managed_policy` as defined below.<br/>    (Required) `telemetry_types` - A set of telemetry types that source accounts can share with the monitoring account. At least one telemetry type is required. Valid values are `AWS::CloudWatch::Metric`, `AWS::Logs::LogGroup`, `AWS::XRay::Trace`, `AWS::ApplicationInsights::Application`, `AWS::InternetMonitor::Monitor`, `AWS::ApplicationSignals::Service`, `AWS::ApplicationSignals::ServiceLevelObjective`.<br/>    (Optional) `allowed_source_accounts` - A list of AWS account IDs allowed to share data with the monitoring account. Defaults to `[]`.<br/>    (Optional) `allowed_source_organizations` - A list of AWS organization IDs whose member accounts can share data with the monitoring account. Defaults to `[]`.<br/>    (Optional) `allowed_source_organization_paths` - A list of organization paths of AWS accounts allowed to share data with the monitoring account. Defaults to `[]`. | <pre>object({<br/>    telemetry_types                   = set(string)<br/>    allowed_source_accounts           = optional(list(string), [])<br/>    allowed_source_organizations      = optional(list(string), [])<br/>    allowed_source_organization_paths = optional(list(string), [])<br/>  })</pre> | `null` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_policy"></a> [policy](#input\_policy) | (Optional) A valid policy JSON document. The resource-based policy defines which source accounts can create or update links to the sink. Cannot be specified with `managed_policy`. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the CloudWatch OAM sink. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the CloudWatch OAM sink. |
| <a name="output_name"></a> [name](#output\_name) | The name of the CloudWatch OAM sink. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the CloudWatch OAM sink is created. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
<!-- END_TF_DOCS -->
