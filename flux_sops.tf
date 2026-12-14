# Flux's kustomize-controller decrypts SOPS-encrypted secrets with this
# role via EKS Pod Identity (built in to Auto Mode clusters); no OIDC
# provider or service account annotations are required.

data "aws_iam_policy_document" "pod_identity_assume_role" {
  statement {
    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
    ]
    principals {
      identifiers = ["pods.eks.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_iam_role" "sops_decrypt" {
  provider = aws.provisionaccount

  assume_role_policy = data.aws_iam_policy_document.pod_identity_assume_role.json
  description        = "Allows Flux's kustomize-controller to decrypt SOPS secrets."
  name               = "${var.eks_cluster_name}-sops-decrypt"
}

data "aws_iam_policy_document" "sops_decrypt" {
  statement {
    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
    ]
    resources = [aws_kms_key.sops.arn]
  }
}

resource "aws_iam_role_policy" "sops_decrypt" {
  provider = aws.provisionaccount

  name   = "DecryptSopsSecrets"
  policy = data.aws_iam_policy_document.sops_decrypt.json
  role   = aws_iam_role.sops_decrypt.name
}

resource "aws_eks_pod_identity_association" "sops_decrypt" {
  provider = aws.provisionaccount

  cluster_name    = aws_eks_cluster.enrollment.name
  namespace       = var.flux_namespace
  role_arn        = aws_iam_role.sops_decrypt.arn
  service_account = var.flux_kustomize_controller_service_account
}
