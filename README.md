# terraform-aws-cloudwatch

![GitHub release (latest SemVer)](https://img.shields.io/github/v/release/tedilabs/terraform-aws-cloudwatch?color=blue&sort=semver&style=flat-square)
![GitHub](https://img.shields.io/github/license/tedilabs/terraform-aws-cloudwatch?color=blue&style=flat-square)
[![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen?logo=pre-commit&logoColor=white&style=flat-square)](https://github.com/pre-commit/pre-commit)

Terraform modules for Amazon CloudWatch alarms, logs, metric streams, and cross-account observability.

- [composite-alarm](./modules/composite-alarm)
- [log-account-policy](./modules/log-account-policy)
- [log-group](./modules/log-group)
- [log-policy](./modules/log-policy)
- [metric-alarm](./modules/metric-alarm)
- [metric-stream](./modules/metric-stream)
- [oam-link](./modules/oam-link)
- [oam-sink](./modules/oam-sink)


## Updating existing configurations

Use the new package address and the short module name, for example `tedilabs/cloudwatch/aws//modules/log-group`. Keep the existing module block label to preserve Terraform resource addresses. Run `terraform init -upgrade` and review the plan before applying.

The package and module names are part of the default tags and generated resource group names. Set `resource_group.name` to the existing group name if you need to preserve it.


## Target AWS Services

Terraform Modules from [this package](https://github.com/tedilabs/terraform-aws-cloudwatch) were written to manage the following AWS Services with Terraform.

- **AWS CloudWatch**
  - Alarms
  - Logs
    - Account Policy
    - Log Groups
    - Resource Policy
  - Metrics
    - Metric Streams
  - OAM (Observability Access Manager)
    - Sink (Monitoring Account)
    - Link (Source Account)


## Examples

### AWS CloudWatch

#### Composite Alarms

- [CloudWatch Composite Alarm](./examples/composite-alarm)

#### Logs

- [CloudWatch Log Account Policy for Field Indexing](./examples/log-account-policy)
- [CloudWatch Log Group Simple](./examples/log-group-simple)
- [CloudWatch Log Group Full](./examples/log-group-full)
- [CloudWatch Log Policy for OpenSearch](./examples/log-policy-es)
- [CloudWatch Log Policy for Route53](./examples/log-policy-route53)

#### Metric Alarms

- [CloudWatch Metric Alarm](./examples/metric-alarm)

#### Metric Streams

- [CloudWatch Metric Stream](./examples/metric-stream)

#### OAM (Observability Access Manager)

- [CloudWatch OAM Cross Account Observability](./examples/oam-cross-account-observability)


## Self Promotion

Like this project? Follow the repository on [GitHub](https://github.com/tedilabs/terraform-aws-cloudwatch). And if you're feeling especially charitable, follow **[posquit0](https://github.com/posquit0)** on GitHub.


## License

Provided under the terms of the [Apache License](LICENSE).

Copyright © 2022-2026, [Byungjin Park](https://www.posquit0.com).