output "sink" {
  description = "The OAM sink in the monitoring account."
  value       = module.sink
}

output "link" {
  description = "The OAM link in the source account."
  value       = module.link
}
