provider "aws" {
  region = "us-east-1"
}


###################################################
# CloudWatch Logs Account Policy
###################################################

module "log_account_policy" {
  source = "../../modules/log-account-policy"

  name = "application-request-index"
  type = "FIELD_INDEX_POLICY"
  policy = jsonencode({
    Fields = ["requestId", "transactionId"]
  })

  selection_criteria = "LogGroupNamePrefix=\"/tedilabs/example/\""
}
