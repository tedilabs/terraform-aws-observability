variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "scope" {
  description = "(Optional) The scope of the CloudWatch Logs resource policy. Valid values are `ACCOUNT` (default) and `RESOURCE`. Changing the scope replaces the policy."
  type        = string
  default     = "ACCOUNT"
  nullable    = false

  validation {
    condition     = contains(["ACCOUNT", "RESOURCE"], var.scope)
    error_message = "Valid values for `scope` are `ACCOUNT` and `RESOURCE`."
  }
}

variable "name" {
  description = "(Required) The policy name for `ACCOUNT` scope or the exact name of an existing log group for `RESOURCE` scope."
  type        = string
  nullable    = false

  validation {
    condition = var.scope != "RESOURCE" || (
      can(regex("^[a-zA-Z0-9_./#-]{1,512}$", var.name)) && !startswith(var.name, "aws/")
    )
    error_message = "For `RESOURCE` scope, `name` must be a valid log group name without wildcards, an ARN or a stream suffix."
  }
}

variable "service" {
  description = "(Required) Specify the identity of the AWS service principal to allow delivering logs to this account. Valid values are `delivery.logs.amazonaws.com`, `es.amazonaws.com`, `events.amazonaws.com`, `route53.amazonaws.com`. Route 53 public DNS query logging requires both the log group and the resource policy in `us-east-1`."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["delivery.logs.amazonaws.com", "es.amazonaws.com", "events.amazonaws.com", "route53.amazonaws.com"], var.service)
    error_message = "Valid values for `service` are `delivery.logs.amazonaws.com`, `es.amazonaws.com`, `events.amazonaws.com`, `route53.amazonaws.com`."
  }
}

variable "statements" {
  description = <<EOF
  (Optional) A list of policy statements. For `RESOURCE` scope, provide at least one statement. Use `[{}]` to explicitly allow delivery without source conditions.
    (Required for `ACCOUNT`) `log_groups` - A list of log group names or patterns. Exact names grant access to all streams in the group (`:*`). Wildcards and explicit stream selectors are preserved. Use `*` to allow all log groups. Omit this field for `RESOURCE` scope, which targets the group specified by `name`.
    (Optional) `account_whitelist` - A whitelist of AWS Account IDs making the call to CloudWatch Logs.
    (Optional) `resource_whitelist` - A whitelist of the ARN of AWS resources making the call to CloudWatch Logs.
  EOF
  type        = list(map(set(string)))
  default     = []
  nullable    = false

  validation {
    condition     = var.scope != "RESOURCE" || length(var.statements) > 0
    error_message = "For `RESOURCE` scope, provide at least one statement. Use `[{}]` to allow delivery without source conditions."
  }

  validation {
    condition = alltrue([
      for statement in var.statements :
      contains(keys(statement), "log_groups") == (var.scope == "ACCOUNT")
    ])
    error_message = "Each statement must include `log_groups` for `ACCOUNT` scope and omit it for `RESOURCE` scope."
  }

  validation {
    condition = alltrue(flatten([
      for statement in var.statements : [
        for key in keys(statement) :
        contains(["log_groups", "account_whitelist", "resource_whitelist"], key)
      ]
    ]))
    error_message = "Valid keys for each item of `statements` are `log_groups`, `account_whitelist` and `resource_whitelist`."
  }
}
