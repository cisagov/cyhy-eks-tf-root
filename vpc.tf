# The VPC and subnets for the cyhy-enrollment EKS cluster.  This mirrors
# the network layout in cisagov/cyhy-tf-root, with the extra subnet tags
# that EKS Auto Mode's load balancing capability uses for subnet
# discovery.

module "vpc" {
  providers = {
    aws = aws.provisionaccount
  }

  source  = "cloudposse/vpc/aws"
  version = "3.0.1"

  ipv4_primary_cidr_block = var.vpc_cidr_block
  name                    = "cyhy-enrollment"
  namespace               = terraform.workspace
  tags                    = var.tags
}

module "subnets" {
  providers = {
    aws = aws.provisionaccount
  }

  source  = "cloudposse/dynamic-subnets/aws"
  version = "2.4.2"

  availability_zones  = var.aws_availability_zones
  igw_id              = [module.vpc.igw_id]
  ipv4_cidr_block     = [module.vpc.vpc_cidr_block]
  name                = "cyhy-enrollment"
  namespace           = terraform.workspace
  nat_gateway_enabled = true
  # One NAT gateway is plenty for a development deployment.
  max_nats             = 1
  nat_instance_enabled = false
  private_subnets_additional_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
  public_subnets_additional_tags = {
    "kubernetes.io/role/elb" = "1"
  }
  tags   = var.tags
  vpc_id = module.vpc.vpc_id
}
