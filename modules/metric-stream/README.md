# metric-stream

This module streams Amazon CloudWatch metrics to an existing Amazon Data Firehose delivery stream in the same account and AWS Region.

- [`aws_cloudwatch_metric_stream`](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/cloudwatch_metric_stream)

Pass the delivery stream ARN as `firehose_delivery_stream` and the IAM role ARN as `service_role`. The [service role](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-metric-streams-trustpolicy.html) must trust `streams.metrics.cloudwatch.amazonaws.com` and allow `firehose:PutRecord` and `firehose:PutRecordBatch` on the delivery stream.

By default, the stream sends all metrics in the account and Region. Set either `include_filters` or `exclude_filters` to select metrics by namespace and name. An empty set selects the entire namespace. The [example](../../examples/metric-stream) streams all Amazon SQS metrics and three AWS Lambda metrics, with additional percentiles for Lambda duration. Additional statistics incur charges and apply only to metrics selected by the filters.

If the generated resource group name exceeds 127 characters, set `resource_group.name` to a shorter name or set `resource_group.enabled` to `false`.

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
| [aws_cloudwatch_metric_stream.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_stream) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_firehose_delivery_stream"></a> [firehose\_delivery\_stream](#input\_firehose\_delivery\_stream) | (Required) The ARN of the Amazon Data Firehose delivery stream to which CloudWatch sends the metrics. The delivery stream must be in the same account and region as the metric stream. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name for the CloudWatch metric stream. The name must be unique within the region, be between 1 and 255 characters in length, and contain only letters, numbers, hyphens, and underscores. | `string` | n/a | yes |
| <a name="input_service_role"></a> [service\_role](#input\_service\_role) | (Required) The ARN of the IAM role that CloudWatch assumes to write metrics to the Firehose delivery stream. The role must be in the same account as the metric stream. | `string` | n/a | yes |
| <a name="input_exclude_filters"></a> [exclude\_filters](#input\_exclude\_filters) | (Optional) A map of metric namespaces to sets of metric names to exclude from the metric stream. An empty set excludes all metrics in the namespace. Conflicts with `include_filters`. | `map(set(string))` | `{}` | no |
| <a name="input_include_filters"></a> [include\_filters](#input\_include\_filters) | (Optional) A map of metric namespaces to sets of metric names to include in the metric stream. An empty set includes all metrics in the namespace. Conflicts with `exclude_filters`. | `map(set(string))` | `{}` | no |
| <a name="input_linked_accounts_metrics_enabled"></a> [linked\_accounts\_metrics\_enabled](#input\_linked\_accounts\_metrics\_enabled) | (Optional) Whether to include metrics from linked source accounts when the metric stream is in a monitoring account. Defaults to `false`. | `bool` | `false` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_output_format"></a> [output\_format](#input\_output\_format) | (Optional) The output format of the metric stream. Valid values are `json`, `opentelemetry0.7`, `opentelemetry1.0`. Defaults to `json`. | `string` | `"json"` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_statistics_configurations"></a> [statistics\_configurations](#input\_statistics\_configurations) | (Optional) A set of up to 100 configurations for additional statistics to include in the metric stream. Each configuration is defined below.<br/>    (Required) `additional_statistics` - A set of 1 to 20 additional statistics to stream for the selected metrics. Only percentiles, such as `p95` and `p99`, are supported for OpenTelemetry output formats.<br/>    (Required) `include_metrics` - A set of 1 to 100 metrics for which to stream the additional statistics. Each metric is defined below.<br/>      (Required) `namespace` - The metric namespace.<br/>      (Required) `name` - The metric name. | <pre>set(object({<br/>    additional_statistics = set(string)<br/>    include_metrics = set(object({<br/>      namespace = string<br/>      name      = string<br/>    }))<br/>  }))</pre> | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the CloudWatch metric stream. |
| <a name="output_exclude_filters"></a> [exclude\_filters](#output\_exclude\_filters) | A map of metric namespaces to sets of metric names to exclude from the metric stream. |
| <a name="output_firehose_delivery_stream"></a> [firehose\_delivery\_stream](#output\_firehose\_delivery\_stream) | The ARN of the Amazon Data Firehose delivery stream to which CloudWatch sends the metrics. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the CloudWatch metric stream. |
| <a name="output_include_filters"></a> [include\_filters](#output\_include\_filters) | A map of metric namespaces to sets of metric names to include in the metric stream. |
| <a name="output_linked_accounts_metrics_enabled"></a> [linked\_accounts\_metrics\_enabled](#output\_linked\_accounts\_metrics\_enabled) | Whether the metric stream includes metrics from linked source accounts. |
| <a name="output_name"></a> [name](#output\_name) | The name of the CloudWatch metric stream. |
| <a name="output_output_format"></a> [output\_format](#output\_output\_format) | The output format of the metric stream. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region in which the CloudWatch metric stream is created. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_service_role"></a> [service\_role](#output\_service\_role) | The ARN of the IAM role that CloudWatch assumes to write metrics to the Firehose delivery stream. |
| <a name="output_state"></a> [state](#output\_state) | The current state of the CloudWatch metric stream. |
| <a name="output_statistics_configurations"></a> [statistics\_configurations](#output\_statistics\_configurations) | A set of configurations for additional statistics to include in the metric stream.<br/>    `additional_statistics` - A set of additional statistics to stream for the selected metrics.<br/>    `include_metrics` - A set of metrics for which to stream the additional statistics.<br/>      `namespace` - The metric namespace.<br/>      `name` - The metric name. |
<!-- END_TF_DOCS -->
