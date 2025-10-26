output "record_fqdn" {
  description = "Fully qualified domain name"
  value       = var.create_dns_record ? aws_route53_record.main[0].fqdn : ""
}

output "wildcard_fqdn" {
  description = "Wildcard FQDN"
  value       = var.create_wildcard ? aws_route53_record.wildcard[0].fqdn : ""
}
