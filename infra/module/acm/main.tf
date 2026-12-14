resource "aws_acm_certificate" "cert" {
  domain_name       = var.domain_name
  validation_method = "DNS"
}

data "cloudflare_zone" "confibrahim_zone" {
  filter = {
    name = "confibrahim.co.uk"
  }
}

resource "cloudflare_dns_record" "generated_validation" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options :
    dvo.domain_name => {
      name  = trimsuffix(trimsuffix(dvo.resource_record_name, "."), ".${data.cloudflare_zone.confibrahim_zone.name}")
      value = trimsuffix(dvo.resource_record_value, ".")
    }
  }

  zone_id = data.cloudflare_zone.confibrahim_zone.id
  name    = each.value.name
  type    = "CNAME"
  content = each.value.value
  proxied = false
  ttl = 3600
}

resource "aws_acm_certificate_validation" "app" {
  certificate_arn         = aws_acm_certificate.cert.arn
  validation_record_fqdns = [for record in cloudflare_dns_record.generated_validation : record.name]
  
}