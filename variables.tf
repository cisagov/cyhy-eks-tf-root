# ------------------------------------------------------------------------------
# REQUIRED PARAMETERS
#
# You must provide a value for each of these parameters.
# ------------------------------------------------------------------------------

# (none)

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

variable "vpc_cidr_block" {
  default     = "10.231.0.0/16"
  description = "The CIDR block to use for the cyhy-enrollment VPC (e.g. \"10.231.0.0/16\")."
  nullable    = false
  type        = string
}
