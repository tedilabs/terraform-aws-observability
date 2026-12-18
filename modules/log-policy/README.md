# log-policy

This module manages one [CloudWatch Logs resource policy](https://docs.aws.amazon.com/AmazonCloudWatchLogs/latest/APIReference/API_PutResourcePolicy.html).

- `aws_cloudwatch_log_resource_policy`

With the default `ACCOUNT` scope, `name` identifies the policy and each statement specifies its own `log_groups`.

With `RESOURCE` scope, `name` identifies one log group in the selected region. Pass the group's name directly from Terraform to ensure the group exists before the policy is attached. Omit `log_groups` from every statement.

```hcl
scope   = "RESOURCE"
name    = aws_cloudwatch_log_group.app.name
service = "delivery.logs.amazonaws.com"

statements = [{
  account_whitelist  = ["111122223333"]
  resource_whitelist = ["arn:aws:logs:us-east-1:111122223333:*"]
}]
```

Use the source account and ARN for your integration. Use `statements = [{}]` only when you intend to allow delivery without source conditions.

Changing `scope` replaces the policy. Each group can have one resource-scoped policy. Check for an [automatically created delivery policy](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AWS-logs-infrastructure-CWL.html) before managing that group. This module manages the entire document.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.36 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.36 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_log_resource_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_resource_policy) | resource |
| [aws_caller_identity.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_region.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The policy name for `ACCOUNT` scope or the exact name of an existing log group for `RESOURCE` scope. | `string` | n/a | yes |
| <a name="input_service"></a> [service](#input\_service) | (Required) Specify the identity of the AWS service principal to allow delivering logs to this account. Valid values are `delivery.logs.amazonaws.com`, `es.amazonaws.com`, `events.amazonaws.com`, `route53.amazonaws.com`. Route 53 public DNS query logging requires both the log group and the resource policy in `us-east-1`. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_scope"></a> [scope](#input\_scope) | (Optional) The scope of the CloudWatch Logs resource policy. Valid values are `ACCOUNT` (default) and `RESOURCE`. Changing the scope replaces the policy. | `string` | `"ACCOUNT"` | no |
| <a name="input_statements"></a> [statements](#input\_statements) | (Optional) A list of policy statements. For `RESOURCE` scope, provide at least one statement. Use `[{}]` to explicitly allow delivery without source conditions.<br/>    (Required for `ACCOUNT`) `log_groups` - A list of log group names or patterns. Exact names grant access to all streams in the group (`:*`). Wildcards and explicit stream selectors are preserved. Use `*` to allow all log groups. Omit this field for `RESOURCE` scope, which targets the group specified by `name`.<br/>    (Optional) `account_whitelist` - A whitelist of AWS Account IDs making the call to CloudWatch Logs.<br/>    (Optional) `resource_whitelist` - A whitelist of the ARN of AWS resources making the call to CloudWatch Logs. | `list(map(set(string)))` | `[]` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_name"></a> [name](#output\_name) | The policy name for `ACCOUNT` scope or the log group name for `RESOURCE` scope. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the CloudWatch Logs resource policy is created. |
| <a name="output_revision_id"></a> [revision\_id](#output\_revision\_id) | The revision ID of the log group's resource policy, or `null` for `ACCOUNT` scope. |
| <a name="output_scope"></a> [scope](#output\_scope) | The scope of the CloudWatch Logs resource policy (`ACCOUNT` or `RESOURCE`). |
| <a name="output_service"></a> [service](#output\_service) | The identity of the AWS service principal which is allowed to deliver logs to this account. |
| <a name="output_statements"></a> [statements](#output\_statements) | The effective log groups and source conditions for each policy statement, keyed by statement ID. |
<!-- END_TF_DOCS -->
