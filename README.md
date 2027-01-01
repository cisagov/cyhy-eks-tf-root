# cyhy-eks-tf-root #

[![GitHub Build Status](https://github.com/cisagov/cyhy-eks-tf-root/workflows/build/badge.svg)](https://github.com/cisagov/cyhy-eks-tf-root/actions)
[![License](https://img.shields.io/github/license/cisagov/cyhy-eks-tf-root)](https://spdx.org/licenses/)
[![CodeQL](https://github.com/cisagov/cyhy-eks-tf-root/workflows/CodeQL/badge.svg)](https://github.com/cisagov/cyhy-eks-tf-root/actions/workflows/codeql-analysis.yml)

This is a Terraform root module that deploys the Kubernetes platform
for Cyber Hygiene (CyHy) services in AWS: a VPC, an [EKS Auto
Mode](https://docs.aws.amazon.com/eks/latest/userguide/automode.html)
cluster, ECR repositories for application images, a KMS key for
SOPS-encrypted GitOps secrets, and the IAM plumbing that connects them
(GitHub Actions OIDC federation for image pushes and an EKS Pod
Identity role that allows Flux to decrypt secrets).

Workloads are deployed via GitOps from a cluster configuration
repository, not from this Terraform.  The [CyHy enrollment
application](https://github.com/cisagov/cyhy-enrollment) is the first
such workload.

## Pre-requisites ##

- [Terraform](https://www.terraform.io/) installed on your system.
- An accessible AWS S3 bucket to store Terraform state.  The bucket
  name is supplied at `terraform init` time (see
  [`backend.tf`](backend.tf)).
- An accessible AWS DynamoDB database to store the Terraform state
  lock (specified in [`backend.tf`](backend.tf)).
- To configure the Cyber Hygiene account, we strongly recommend using
  [`cisagov/cool-accounts-cyhy-tf-root`](https://github.com/cisagov/cool-accounts-cyhy-tf-root).
- A Terraform [variables](variables.tf) file customized for your use
  case, for example:

  ```hcl
  tags = {
    Application = "Cyber Hygiene"
    Team        = "VM Fusion - Development"
    Workspace   = "<workspace>"
  }
  ```

## Usage ##

```console
terraform init -backend-config=<workspace>.tfconfig
terraform workspace new <workspace>
terraform apply -var-file=<workspace>.tfvars
```

where the tfconfig file supplies the Terraform state bucket name:

```hcl
bucket = "<terraform_state_bucket>"
```

<!-- BEGIN_TF_DOCS -->
## Requirements ##

| Name | Version |
| ---- | ------- |
| terraform | >= 1.1 |
| aws | ~> 6.7 |

## Providers ##

| Name | Version |
| ---- | ------- |
| aws | ~> 6.7 |
| aws.provisionaccount | ~> 6.7 |
| aws.route53resourcechange | ~> 6.7 |
| terraform | n/a |

## Modules ##

| Name | Source | Version |
| ---- | ------ | ------- |
| subnets | cloudposse/dynamic-subnets/aws | 2.4.2 |
| vpc | cloudposse/vpc/aws | 2.2.0 |

## Resources ##

| Name | Type |
| ---- | ---- |
| [aws_acm_certificate.enrollment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.enrollment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_ecr_lifecycle_policy.enrollment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_lifecycle_policy) | resource |
| [aws_ecr_repository.enrollment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository) | resource |
| [aws_eks_cluster.enrollment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster) | resource |
| [aws_eks_pod_identity_association.sops_decrypt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_pod_identity_association) | resource |
| [aws_iam_openid_connect_provider.github](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider) | resource |
| [aws_iam_role.eks_cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.eks_node](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.github_actions_ecr_push](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.sops_decrypt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.ecr_push](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.eks_load_balancing_supplement](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.sops_decrypt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.eks_cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_node](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kms_alias.sops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.sops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_route53_record.enrollment_alias](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.enrollment_cert_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_wafv2_web_acl.dev_gate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_caller_identity.cyhy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.ecr_push](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.eks_cluster_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.eks_load_balancing_supplement](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.eks_node_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.github_actions_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.pod_identity_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sops_decrypt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_lb.enrollment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/lb) | data source |
| [terraform_remote_state.dns_cyber_dhs_gov](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/data-sources/remote_state) | data source |

## Inputs ##

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| aws\_availability\_zones | The list of AWS availability zones to deploy into (e.g. ["us-east-1a", "us-east-1b", "us-east-1c"]). | `list(string)` | ```[ "us-east-1a", "us-east-1b", "us-east-1c" ]``` | no |
| aws\_region | The AWS region to deploy into (e.g. "us-east-1"). | `string` | `"us-east-1"` | no |
| create\_enrollment\_alias\_records | Whether to create the alias records that point the enrollment hostname at the application's load balancer.  Set this to false when bootstrapping a new deployment, since the load balancer does not exist until the Kubernetes Ingress for the enrollment application has been created. | `bool` | `true` | no |
| ecr\_images\_to\_keep | The number of images to retain in each ECR repository before the lifecycle policy expires the oldest. | `number` | `20` | no |
| ecr\_repository\_names | The names of the ECR repositories to create for the enrollment application images. | `list(string)` | ```[ "cyhy-enrollment-api", "cyhy-enrollment-db", "cyhy-enrollment-frontend" ]``` | no |
| eks\_cluster\_name | The name of the EKS cluster (also used to prefix the IAM roles associated with the cluster). | `string` | `"cyhy"` | no |
| eks\_cluster\_version | The Kubernetes version of the EKS cluster (e.g. "1.37"). | `string` | `"1.37"` | no |
| eks\_endpoint\_public\_access | Whether the EKS cluster API endpoint is reachable from the internet (true is reasonable for a development deployment; access is still authenticated and authorized via IAM). | `bool` | `true` | no |
| enrollment\_hostname\_label | The DNS label that is prepended to the delegated zone's domain name to form the enrollment application's hostname (e.g. a label of "enroll" in a zone named "example.gov" yields "enroll.example.gov"). | `string` | `"cyhy"` | no |
| enrollment\_ingress\_stack | The namespace/name of the Kubernetes Ingress that fronts the enrollment application; EKS Auto Mode's load balancer controller records it in the ingress.eks.amazonaws.com/stack tag on the load balancer it creates, and the alias records find the load balancer by that tag. | `string` | `"enrollment/enrollment"` | no |
| flux\_kustomize\_controller\_service\_account | The name of the Kubernetes service account used by Flux's kustomize-controller (granted SOPS KMS decryption via EKS Pod Identity). | `string` | `"kustomize-controller"` | no |
| flux\_namespace | The Kubernetes namespace where Flux is installed. | `string` | `"flux-system"` | no |
| github\_organization\_id | The numeric GitHub id of the organization that owns github\_repository (part of the immutable OIDC subject claim). | `string` | `"18539691"` | no |
| github\_repository | The GitHub repository (owner/name) whose Actions workflows may assume the ECR push role. | `string` | `"cisagov/cyhy-enrollment"` | no |
| github\_repository\_id | The numeric GitHub id of github\_repository (part of the immutable OIDC subject claim). | `string` | `"1504685311"` | no |
| tags | Tags to apply to all AWS resources created (e.g. {"Team": "VM Fusion - Development", "Application": "CyHy Enrollment"}). | `map(string)` | `{}` | no |
| terraform\_state\_bucket | The name of the S3 bucket where Terraform state is stored (e.g. "my-terraform-state-bucket"). | `string` | n/a | yes |
| vpc\_cidr\_block | The CIDR block to use for the cyhy-enrollment VPC (e.g. "10.231.0.0/16"). | `string` | `"10.231.0.0/16"` | no |
| waf\_rate\_limit | The maximum number of requests a single IP address may make in any five-minute window before further requests from it are blocked by the development deployment's WAF gate (e.g. 600). | `number` | `600` | no |

## Outputs ##

| Name | Description |
| ---- | ----------- |
| ecr\_repository\_urls | A map from ECR repository name to repository URL for the enrollment application images. |
| eks\_cluster | The CyHy EKS cluster. |
| enrollment\_certificate\_arn | The ARN of the ACM certificate for the enrollment application's hostname. |
| enrollment\_hostname | The fully-qualified hostname where the enrollment form is served. |
| github\_actions\_ecr\_push\_role | The IAM role that GitHub Actions workflows in the application repository assume to push images to ECR. |
| sops\_decrypt\_role | The IAM role that Flux's kustomize-controller uses (via EKS Pod Identity) to decrypt SOPS-managed secrets. |
| sops\_kms\_key | The KMS key that SOPS uses to encrypt Kubernetes secrets in the cluster configuration repository. |
| subnets | The subnets within the cyhy-enrollment VPC. |
| vpc | The cyhy-enrollment VPC. |
| waf\_web\_acl | The WAF web ACL that the development deployment's Ingress attaches to its ALB. |
<!-- END_TF_DOCS -->

## Notes ##

Running `pre-commit` requires running `terraform init` in every
directory that contains Terraform code. In this repository, that is
only the main directory.

## Contributing ##

We welcome contributions!  Please see [`CONTRIBUTING.md`](CONTRIBUTING.md) for
details.

## License ##

This project is in the worldwide [public domain](LICENSE).

This project is in the public domain within the United States, and
copyright and related rights in the work worldwide are waived through
the [CC0 1.0 Universal public domain
dedication](https://creativecommons.org/publicdomain/zero/1.0/).

All contributions to this project will be released under the CC0
dedication. By submitting a pull request, you are agreeing to comply
with this waiver of copyright interest.
