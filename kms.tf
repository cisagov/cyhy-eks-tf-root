# The KMS key used by SOPS to encrypt Kubernetes secrets in the cluster
# configuration repository.  Flux's kustomize-controller decrypts them
# in-cluster via the EKS Pod Identity role below (see flux_sops.tf).

resource "aws_kms_key" "sops" {
  provider = aws.provisionaccount

  description         = "Encrypts SOPS-managed secrets for the CyHy EKS cluster GitOps repository."
  enable_key_rotation = true
}

resource "aws_kms_alias" "sops" {
  provider = aws.provisionaccount

  name          = "alias/cyhy-eks-sops"
  target_key_id = aws_kms_key.sops.key_id
}
