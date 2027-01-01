# ------------------------------------------------------------------------------
# REQUIRED PARAMETERS
#
# You must provide a value for each of these parameters.
# ------------------------------------------------------------------------------

variable "terraform_state_bucket" {
  description = "The name of the S3 bucket where Terraform state is stored (e.g. \"my-terraform-state-bucket\")."
  nullable    = false
  type        = string
}

# ------------------------------------------------------------------------------
# OPTIONAL PARAMETERS
#
# These parameters have reasonable defaults.
# ------------------------------------------------------------------------------

variable "aws_availability_zones" {
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
  description = "The list of AWS availability zones to deploy into (e.g. [\"us-east-1a\", \"us-east-1b\", \"us-east-1c\"])."
  nullable    = false
  type        = list(string)
}

variable "aws_region" {
  default     = "us-east-1"
  description = "The AWS region to deploy into (e.g. \"us-east-1\")."
  nullable    = false
  type        = string
}

variable "create_enrollment_alias_records" {
  default     = true
  description = "Whether to create the alias records that point the enrollment hostname at the application's load balancer.  Set this to false when bootstrapping a new deployment, since the load balancer does not exist until the Kubernetes Ingress for the enrollment application has been created."
  nullable    = false
  type        = bool
}

variable "ecr_images_to_keep" {
  default     = 20
  description = "The number of images to retain in each ECR repository before the lifecycle policy expires the oldest."
  nullable    = false
  type        = number
}

variable "ecr_repository_names" {
  default     = ["cyhy-enrollment-api", "cyhy-enrollment-db", "cyhy-enrollment-frontend"]
  description = "The names of the ECR repositories to create for the enrollment application images."
  nullable    = false
  type        = list(string)
}

variable "eks_cluster_name" {
  default     = "cyhy"
  description = "The name of the EKS cluster (also used to prefix the IAM roles associated with the cluster)."
  nullable    = false
  type        = string
}

variable "eks_cluster_version" {
  default     = "1.37"
  description = "The Kubernetes version of the EKS cluster (e.g. \"1.37\")."
  nullable    = false
  type        = string
}

variable "eks_endpoint_public_access" {
  default     = true
  description = "Whether the EKS cluster API endpoint is reachable from the internet (true is reasonable for a development deployment; access is still authenticated and authorized via IAM)."
  nullable    = false
  type        = bool
}

variable "enrollment_hostname_label" {
  default     = "cyhy"
  description = "The DNS label that is prepended to the delegated zone's domain name to form the enrollment application's hostname (e.g. a label of \"enroll\" in a zone named \"example.gov\" yields \"enroll.example.gov\")."
  nullable    = false
  type        = string
}

variable "enrollment_ingress_stack" {
  default     = "enrollment/enrollment"
  description = "The namespace/name of the Kubernetes Ingress that fronts the enrollment application; EKS Auto Mode's load balancer controller records it in the ingress.eks.amazonaws.com/stack tag on the load balancer it creates, and the alias records find the load balancer by that tag."
  nullable    = false
  type        = string
}

variable "flux_kustomize_controller_service_account" {
  default     = "kustomize-controller"
  description = "The name of the Kubernetes service account used by Flux's kustomize-controller (granted SOPS KMS decryption via EKS Pod Identity)."
  nullable    = false
  type        = string
}

variable "flux_namespace" {
  default     = "flux-system"
  description = "The Kubernetes namespace where Flux is installed."
  nullable    = false
  type        = string
}

variable "github_organization_id" {
  default     = "18539691"
  description = "The numeric GitHub id of the organization that owns github_repository (part of the immutable OIDC subject claim)."
  nullable    = false
  type        = string
}

variable "github_repository" {
  default     = "cisagov/cyhy-enrollment"
  description = "The GitHub repository (owner/name) whose Actions workflows may assume the ECR push role."
  nullable    = false
  type        = string
}

variable "github_repository_id" {
  default     = "1504685311"
  description = "The numeric GitHub id of github_repository (part of the immutable OIDC subject claim)."
  nullable    = false
  type        = string
}

variable "tags" {
  default     = {}
  description = "Tags to apply to all AWS resources created (e.g. {\"Team\": \"VM Fusion - Development\", \"Application\": \"CyHy Enrollment\"})."
  nullable    = false
  type        = map(string)
}

variable "waf_captcha_immunity_time" {
  # Half a day: the enrollment form is a single-page app that touches
  # the server only at first load and final submit, so a short immunity
  # window expires invisibly mid-form and fails the submission.
  default     = 43200
  description = "How long (in seconds) a solved CAPTCHA exempts a client from being re-challenged by the development deployment's WAF gate."
  nullable    = false
  type        = number
}

variable "waf_rate_limit" {
  # The enrollment form is a single-page application: a legitimate
  # client loads the page once and submits it once, so even many users
  # sharing one NAT or VPN egress address sit far below this ceiling.
  # Its purpose is to cap what a scripted client can do with a
  # harvested CAPTCHA token during the token's immunity window.
  default     = 600
  description = "The maximum number of requests a single IP address may make in any five-minute window before further requests from it are blocked by the development deployment's WAF gate (e.g. 600)."
  nullable    = false
  type        = number
}

variable "vpc_cidr_block" {
  default     = "10.231.0.0/16"
  description = "The CIDR block to use for the cyhy-enrollment VPC (e.g. \"10.231.0.0/16\")."
  nullable    = false
  type        = string
}
