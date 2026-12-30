# An EKS cluster in Auto Mode: AWS manages the nodes, storage, and load
# balancing capabilities, so no node groups, add-ons, or controllers are
# defined here.  Everything above the cluster line (Flux, CNPG, the
# application) is deployed via GitOps from the cluster configuration
# repository, not from Terraform.

# ------------------------------------------------------------------------------
# The cluster IAM role.  Auto Mode requires sts:TagSession in addition
# to sts:AssumeRole in the trust policy.
# ------------------------------------------------------------------------------
data "aws_iam_policy_document" "eks_cluster_assume_role" {
  statement {
    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
    ]
    principals {
      identifiers = ["eks.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_iam_role" "eks_cluster" {
  provider = aws.provisionaccount

  assume_role_policy = data.aws_iam_policy_document.eks_cluster_assume_role.json
  name               = "${var.eks_cluster_name}-cluster"
}

resource "aws_iam_role_policy_attachment" "eks_cluster" {
  provider = aws.provisionaccount

  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSBlockStoragePolicy",
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
    "arn:aws:iam::aws:policy/AmazonEKSComputePolicy",
    "arn:aws:iam::aws:policy/AmazonEKSLoadBalancingPolicy",
    "arn:aws:iam::aws:policy/AmazonEKSNetworkingPolicy",
  ])

  policy_arn = each.value
  role       = aws_iam_role.eks_cluster.name
}

# The managed AmazonEKSLoadBalancingPolicy has not caught up with the
# EC2 quota-validation call that CreateLoadBalancer now makes; without
# it, Auto Mode cannot provision ALBs (observed as AccessDenied on
# ec2:ValidateSecurityGroupQuotasForInterface). Drop this supplement
# once the managed policy includes the action.
data "aws_iam_policy_document" "eks_load_balancing_supplement" {
  statement {
    actions = [
      "ec2:ValidateSecurityGroupQuotasForInterface",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "eks_load_balancing_supplement" {
  provider = aws.provisionaccount

  name   = "LoadBalancingManagedPolicySupplement"
  policy = data.aws_iam_policy_document.eks_load_balancing_supplement.json
  role   = aws_iam_role.eks_cluster.name
}

# ------------------------------------------------------------------------------
# The node IAM role used by Auto Mode-managed instances.
# ------------------------------------------------------------------------------
data "aws_iam_policy_document" "eks_node_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      identifiers = ["ec2.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_iam_role" "eks_node" {
  provider = aws.provisionaccount

  assume_role_policy = data.aws_iam_policy_document.eks_node_assume_role.json
  name               = "${var.eks_cluster_name}-node"
}

resource "aws_iam_role_policy_attachment" "eks_node" {
  provider = aws.provisionaccount

  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly",
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodeMinimalPolicy",
  ])

  policy_arn = each.value
  role       = aws_iam_role.eks_node.name
}

# ------------------------------------------------------------------------------
# The cluster itself.
# ------------------------------------------------------------------------------
resource "aws_eks_cluster" "enrollment" {
  provider = aws.provisionaccount

  access_config {
    authentication_mode = "API"
    # The role applying this configuration gets cluster admin; further
    # operator access is granted via EKS access entries.
    bootstrap_cluster_creator_admin_permissions = true
  }
  bootstrap_self_managed_addons = false
  compute_config {
    enabled       = true
    node_pools    = ["general-purpose", "system"]
    node_role_arn = aws_iam_role.eks_node.arn
  }
  kubernetes_network_config {
    elastic_load_balancing {
      enabled = true
    }
  }
  name     = var.eks_cluster_name
  role_arn = aws_iam_role.eks_cluster.arn
  storage_config {
    block_storage {
      enabled = true
    }
  }
  version = var.eks_cluster_version
  vpc_config {
    endpoint_private_access = true
    endpoint_public_access  = var.eks_endpoint_public_access
    subnet_ids              = module.subnets.private_subnet_ids
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster,
    aws_iam_role_policy_attachment.eks_node,
  ]
}
