# The certificate for the enrollment application's hostname.  It names
# the hostname exactly: the delegated zone's CAA record forbids wildcard
# issuance.  The hostname's zone is HSTS-preloaded (all of .gov is), so
# browsers require TLS from the very first request; this certificate
# must exist before the hostname's alias records are created.

resource "aws_acm_certificate" "enrollment" {
  provider = aws.provisionaccount

  domain_name       = local.enrollment_hostname
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# The DNS records that prove control of the hostname to ACM.
resource "aws_route53_record" "enrollment_cert_validation" {
  provider = aws.route53resourcechange

  for_each = {
    for dvo in aws_acm_certificate.enrollment.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = local.dns_zone.zone_id
}

resource "aws_acm_certificate_validation" "enrollment" {
  provider = aws.provisionaccount

  certificate_arn         = aws_acm_certificate.enrollment.arn
  validation_record_fqdns = [for record in aws_route53_record.enrollment_cert_validation : record.fqdn]
}
