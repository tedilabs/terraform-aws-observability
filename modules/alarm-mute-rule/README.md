# alarm-mute-rule

This module creates a CloudWatch alarm mute rule that suppresses alarm actions during one-time or recurring maintenance windows.

- [`aws_cloudwatch_alarm_mute_rule`](https://registry.terraform.io/providers/hashicorp/aws/6.42.0/docs/resources/cloudwatch_alarm_mute_rule)

CloudWatch continues to evaluate the targeted alarms. If an alarm ends a window in a different state than it started, CloudWatch runs the actions for its current state. See [Alarm mute rules](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/alarm-mute-rules.html).

This module applies resource tags and omits the resource group because AWS does not list alarm mute rules among the [resource types supported by tag-based groups](https://docs.aws.amazon.com/ARG/latest/userguide/supported-resources.html).

See the [weekly maintenance example](../../examples/alarm-mute-rule). For a one-time window, use the following schedule.

```hcl
schedule = {
  expression = "at(2030-01-01T02:00)"
  duration   = "PT30M"
  timezone   = "Asia/Seoul"
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.42 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.42 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_alarm_mute_rule.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_alarm_mute_rule) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name for the CloudWatch alarm mute rule. This name must be unique within the region. | `string` | n/a | yes |
| <a name="input_schedule"></a> [schedule](#input\_schedule) | (Required) A configuration of the schedule for the CloudWatch alarm mute rule. `schedule` as defined below.<br/>    (Required) `expression` - The schedule expression for the mute window. Specify a five-field `cron()` expression for recurring windows or an `at()` expression for a one-time window. For example, `cron(0 2 * * SUN)` or `at(2030-01-01T02:00)`.<br/>    (Required) `duration` - The duration of each mute window in ISO 8601 format. The duration must be between 1 minute (`PT1M`) and 15 days (`P15D`).<br/>    (Optional) `timezone` - The time zone used to evaluate the schedule expression. For example, `Asia/Seoul`. Defaults to `UTC`.<br/>    (Optional) `start_date` - The date and time when the rule takes effect, in RFC 3339 format with seconds set to `00`. Only valid for `cron()` expressions.<br/>    (Optional) `expire_date` - The date and time when the rule expires, in RFC 3339 format with seconds set to `00`. Only valid for `cron()` expressions. | <pre>object({<br/>    expression  = string<br/>    duration    = string<br/>    timezone    = optional(string, "UTC")<br/>    start_date  = optional(string)<br/>    expire_date = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_alarm_names"></a> [alarm\_names](#input\_alarm\_names) | (Optional) A set of CloudWatch metric or composite alarm names. The rule mutes all actions for these alarms. The alarms must be in the same account and region as the alarm mute rule. Up to 100 alarms are allowed. | `set(string)` | `[]` | no |
| <a name="input_description"></a> [description](#input\_description) | (Optional) The description for the CloudWatch alarm mute rule. | `string` | `"Managed by Terraform."` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_alarm_names"></a> [alarm\_names](#output\_alarm\_names) | The set of names of the CloudWatch alarms targeted by the alarm mute rule. |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the CloudWatch alarm mute rule. |
| <a name="output_description"></a> [description](#output\_description) | The description for the CloudWatch alarm mute rule. |
| <a name="output_name"></a> [name](#output\_name) | The name for the CloudWatch alarm mute rule. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the alarm mute rule is created. |
| <a name="output_schedule"></a> [schedule](#output\_schedule) | The schedule for the CloudWatch alarm mute rule.<br/>    `expression` - The schedule expression for the mute window.<br/>    `duration` - The duration of each mute window in ISO 8601 format.<br/>    `timezone` - The time zone used to evaluate the schedule expression.<br/>    `start_date` - The date and time when the rule takes effect.<br/>    `expire_date` - The date and time when the rule expires. |
| <a name="output_status"></a> [status](#output\_status) | The current status of the CloudWatch alarm mute rule. Valid values are `SCHEDULED`, `ACTIVE`, `EXPIRED`. |
| <a name="output_type"></a> [type](#output\_type) | The type of the CloudWatch alarm mute rule. Valid values are `ONE_TIME`, `RECURRING`. |
| <a name="output_updated_at"></a> [updated\_at](#output\_updated\_at) | The date and time when the CloudWatch alarm mute rule was last updated. |
<!-- END_TF_DOCS -->
