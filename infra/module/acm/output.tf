output zone_id {
  description = "The ID of the Route 53 hosted zone."
  value       = aws_route53_zone.snipe-it-zone.zone_id
}

output validation_record_name {
  description = "The name of the DNS validation record for the ACM certificate."
  value       = aws_acm_certificate.snipe-it-cert.domain_validation_options[0].resource_record_name
}

output validation_record_type {
  description = "The type of the DNS validation record for the ACM certificate."
  value       = aws_acm_certificate.snipe-it-cert.domain_validation_options[0].resource_record_type
}

output validation_record_value {
  description = "The value of the DNS validation record for the ACM certificate."
  value       = aws_acm_certificate.snipe-it-cert.domain_validation_options[0].resource_record_value
}

output validation_record_fqdn {
  description = "The fully qualified domain name (FQDN) of the DNS validation record for the ACM certificate."
  value       = aws_route53_record.snipe-it-cert[0].fqdn
}

