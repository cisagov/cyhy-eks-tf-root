# cyhy-enrollment-tf-root #

[![GitHub Build Status](https://github.com/cisagov/cyhy-enrollment-tf-root/workflows/build/badge.svg)](https://github.com/cisagov/cyhy-enrollment-tf-root/actions)
[![License](https://img.shields.io/github/license/cisagov/cyhy-enrollment-tf-root)](https://spdx.org/licenses/)
[![CodeQL](https://github.com/cisagov/cyhy-enrollment-tf-root/workflows/CodeQL/badge.svg)](https://github.com/cisagov/cyhy-enrollment-tf-root/actions/workflows/codeql-analysis.yml)

This is a Terraform root module that stands up the AWS infrastructure
for the [CyHy enrollment
application](https://github.com/cisagov/cyhy-enrollment) in a Cyber
Hygiene (CyHy) account within a COOL deployment: a VPC, an [EKS Auto
Mode](https://docs.aws.amazon.com/eks/latest/userguide/automode.html)
cluster, ECR repositories for the application images, a KMS key for
SOPS-encrypted GitOps secrets, and the IAM plumbing that connects them
(GitHub Actions OIDC federation for image pushes and an EKS Pod
Identity role so Flux can decrypt secrets).

Everything above the cluster line - Flux itself, CloudNativePG, and the
application - is deployed via GitOps from the cluster configuration
repository, not from this Terraform.

## Pre-requisites ##

- [Terraform](https://www.terraform.io/) installed on your system.
- An accessible AWS S3 bucket to store Terraform state, supplied at
  init time (see [`backend.tf`](backend.tf)); each COOL deployment has
  its own state bucket in its Terraform account.
- An accessible AWS DynamoDB database to store the Terraform state lock
  (specified in [`backend.tf`](backend.tf)).
- AWS profiles configured per
  [`cisagov/cool-aws-profiles`](https://github.com/cisagov/cool-aws-profiles):
  `cool-terraform-backend` and `cool-cyhy-provisionaccount`.
- A CyHy account bootstrapped by
  [`cisagov/cool-accounts-cyhy-tf-root`](https://github.com/cisagov/cool-accounts-cyhy-tf-root).
- A Terraform [variables](variables.tf) file customized for your use
  case, for example:

  ```hcl
  tags = {
    Application = "CyHy Enrollment"
    Team        = "VM Fusion - Development"
    Workspace   = "<workspace>"
  }
  ```

## Usage ##

```console
terraform init \
  -backend-config=<tfvars_repo>/cyhy-enrollment-tf-root/<workspace>.tfconfig
terraform workspace new <workspace>
terraform apply -var-file=<tfvars_repo>/cyhy-enrollment-tf-root/<workspace>.tfvars
```

where the tfconfig file supplies the deployment's state bucket name:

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

## Modules ##

| Name | Source | Version |
| ---- | ------ | ------- |
| subnets | cloudposse/dynamic-subnets/aws | 2.4.2 |
| vpc | cloudposse/vpc/aws | 2.2.0 |

## Resources ##

| Name | Type |
| ---- | ---- |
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
| [aws_iam_role_policy.sops_decrypt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.eks_cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.eks_node](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kms_alias.sops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.sops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_caller_identity.cyhy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.ecr_push](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.eks_cluster_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.eks_node_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.github_actions_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.pod_identity_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sops_decrypt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs ##

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| aws\_availability\_zones | The list of AWS availability zones to deploy into (e.g. ["us-east-1a", "us-east-1b", "us-east-1c"]). | `list(string)` | ```[ "us-east-1a", "us-east-1b", "us-east-1c" ]``` | no |
| aws\_region | The AWS region to deploy into (e.g. "us-east-1"). | `string` | `"us-east-1"` | no |
| ecr\_images\_to\_keep | The number of images to retain in each ECR repository before the lifecycle policy expires the oldest. | `number` | `20` | no |
| ecr\_repository\_names | The names of the ECR repositories to create for the enrollment application images. | `list(string)` | ```[ "cyhy-enrollment-api", "cyhy-enrollment-frontend" ]``` | no |
| eks\_cluster\_name | The name of the EKS cluster (also used to prefix the IAM roles associated with the cluster). | `string` | `"cyhy-enrollment"` | no |
| eks\_cluster\_version | The Kubernetes version of the EKS cluster (e.g. "1.33"). | `string` | `"1.33"` | no |
| eks\_endpoint\_public\_access | Whether the EKS cluster API endpoint is reachable from the internet (true is reasonable for a development deployment; access is still authenticated and authorized via IAM). | `bool` | `true` | no |
| flux\_kustomize\_controller\_service\_account | The name of the Kubernetes service account used by Flux's kustomize-controller (granted SOPS KMS decryption via EKS Pod Identity). | `string` | `"kustomize-controller"` | no |
| flux\_namespace | The Kubernetes namespace where Flux is installed. | `string` | `"flux-system"` | no |
| github\_repository | The GitHub repository (owner/name) whose Actions workflows may assume the ECR push role. | `string` | `"cisagov/cyhy-enrollment"` | no |
| tags | Tags to apply to all AWS resources created (e.g. {"Team": "VM Fusion - Development", "Application": "CyHy Enrollment"}). | `map(string)` | `{}` | no |
| vpc\_cidr\_block | The CIDR block to use for the cyhy-enrollment VPC (e.g. "10.231.0.0/16"). | `string` | `"10.231.0.0/16"` | no |

## Outputs ##

| Name | Description |
| ---- | ----------- |
| ecr\_repository\_urls | A map from ECR repository name to repository URL for the enrollment application images. |
| eks\_cluster | The EKS cluster that runs the enrollment application. |
| github\_actions\_ecr\_push\_role | The IAM role that GitHub Actions workflows in the application repository assume to push images to ECR. |
| sops\_decrypt\_role | The IAM role that Flux's kustomize-controller uses (via EKS Pod Identity) to decrypt SOPS-managed secrets. |
| sops\_kms\_key | The KMS key that SOPS uses to encrypt Kubernetes secrets in the cluster configuration repository. |
| subnets | The subnets within the cyhy-enrollment VPC. |
| vpc | The cyhy-enrollment VPC. |
<!-- END_TF_DOCS -->

## Notes ##

- This root module is the first Kubernetes/EKS workload in the COOL;
  there is no in-house precedent for the IAM actions it requires.  The
  `ProvisionAccount` role's policies in
  [`cisagov/cool-accounts-cyhy-tf-root`](https://github.com/cisagov/cool-accounts-cyhy-tf-root)
  do not yet enumerate the EKS/ECR/KMS actions used here, so applying
  as `ProvisionAccount` requires a `ProvisionCyHyEnrollment`-style
  policy to be added there first; until then an account administrator
  can apply this configuration directly.
- Running `pre-commit` requires running `terraform init` in every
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
