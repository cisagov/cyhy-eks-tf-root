# The KMS key used by SOPS to encrypt Kubernetes secrets in the cluster
# configuration repository.  Flux's kustomize-controller decrypts them
# in-cluster via the EKS Pod Identity role below (see flux_sops.tf).

resource "aws_kms_key" "sops" {
  provider = aws.provisionaccount

  description         = "Encrypts SOPS-managed secrets for cyhy-enrollment GitOps."
  enable_key_rotation = true
}

resource "aws_kms_alias" "sops" {
  provider = aws.provisionaccount

  name          = "alias/cyhy-enrollment-sops"
  target_key_id = aws_kms_key.sops.key_id
}
