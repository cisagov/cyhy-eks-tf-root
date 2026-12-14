terraform {
  # If you use any other providers you should also pin them to the
  # major version currently being used.  This practice will help us
  # avoid unwelcome surprises.
  required_providers {
    aws = {
      source = "hashicorp/aws"
      # EKS Auto Mode support (aws_eks_cluster compute_config and
      # aws_eks_pod_identity_association) requires version 5.79 or
      # later; we pin to the major version in use elsewhere in the
      # COOL (see cisagov/cool-assessment-terraform).
      version = "~> 6.7"
    }
  }

  # Version 1.1 of Terraform is the first version to support the
  # nullable key in variable definitions.
  required_version = ">= 1.1"
}
