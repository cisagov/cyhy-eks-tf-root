# Point the enrollment hostname at the application's load balancer.
#
# The load balancer is created in-cluster by the AWS Load Balancer
# Controller reconciling the enrollment application's Ingress, so it
# does not exist until that Ingress does; create_enrollment_alias_records
# exists so a new deployment can be bootstrapped before then.

data "aws_lb" "enrollment" {
  count    = var.create_enrollment_alias_records ? 1 : 0
  provider = aws.provisionaccount

  tags = {
    "elbv2.k8s.aws/cluster" = var.eks_cluster_name
    "ingress.k8s.aws/stack" = var.enrollment_ingress_stack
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
}
