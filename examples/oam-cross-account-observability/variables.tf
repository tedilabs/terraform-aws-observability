variable "source_profile" {
  description = "(Required) The AWS profile used to create the OAM link in the source account. The monitoring account uses the default AWS credentials."
  type        = string
  nullable    = false
}
