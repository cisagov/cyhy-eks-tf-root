# Point the enrollment hostname at the application's load balancer.
#
# The load balancer is created in-cluster by EKS Auto Mode's built-in
# load balancer controller reconciling the enrollment application's
# Ingress, so it does not exist until that Ingress does;
# create_enrollment_alias_records exists so a new deployment can be
# bootstrapped before then.  Note that Auto Mode's controller tags its
# load balancers differently than the open-source controller does.

data "aws_lb" "enrollment" {
  count    = var.create_enrollment_alias_records ? 1 : 0
  provider = aws.provisionaccount

  tags = {
    "eks:eks-cluster-name"            = var.eks_cluster_name
    "ingress.eks.amazonaws.com/stack" = var.enrollment_ingress_stack
  }
}

# The load balancer is IPv4-only (the controller's default
# ip-address-type), so an AAAA record would have nothing to point at.
resource "aws_route53_record" "enrollment_alias" {
  count    = var.create_enrollment_alias_records ? 1 : 0
  provider = aws.route53resourcechange

  alias {
    evaluate_target_health = true
    name                   = data.aws_lb.enrollment[0].dns_name
    zone_id                = data.aws_lb.enrollment[0].zone_id
  }
  name    = local.enrollment_hostname
  type    = "A"
  zone_id = local.dns_zone.zone_id

  # The hostname's zone is HSTS-preloaded, so browsers require working
  # TLS from the very first request; do not make the hostname resolve
  # until the certificate has actually been issued.
  depends_on = [aws_acm_certificate_validation.enrollment]
}
