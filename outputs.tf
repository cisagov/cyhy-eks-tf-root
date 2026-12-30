output "ecr_repository_urls" {
  description = "A map from ECR repository name to repository URL for the enrollment application images."
  value       = { for name, repo in aws_ecr_repository.enrollment : name => repo.repository_url }
}

output "eks_cluster" {
  description = "The CyHy EKS cluster."
  value       = aws_eks_cluster.enrollment
}

output "enrollment_certificate_arn" {
  description = "The ARN of the ACM certificate for the enrollment application's hostname."
  value       = aws_acm_certificate.enrollment.arn
}

output "enrollment_hostname" {
  description = "The fully-qualified hostname where the enrollment form is served."
  value       = local.enrollment_hostname
}

output "github_actions_ecr_push_role" {
  description = "The IAM role that GitHub Actions workflows in the application repository assume to push images to ECR."
  value       = aws_iam_role.github_actions_ecr_push
}

output "sops_decrypt_role" {
  description = "The IAM role that Flux's kustomize-controller uses (via EKS Pod Identity) to decrypt SOPS-managed secrets."
  value       = aws_iam_role.sops_decrypt
}

output "sops_kms_key" {
  description = "The KMS key that SOPS uses to encrypt Kubernetes secrets in the cluster configuration repository."
  value       = aws_kms_key.sops
}

output "subnets" {
  description = "The subnets within the cyhy-enrollment VPC."
  value       = module.subnets
}

output "waf_web_acl" {
  description = "The WAF web ACL (CAPTCHA gate) that the development deployment's Ingress attaches to its ALB."
  value       = aws_wafv2_web_acl.dev_gate
}

output "vpc" {
  description = "The cyhy-enrollment VPC."
  value       = module.vpc
}
