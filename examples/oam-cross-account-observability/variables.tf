variable "source_profile" {
  description = "The AWS profile for the source account. The monitoring account uses the default AWS credentials."
  type        = string
  nullable    = false
}
