# This is the "default" provider that is used to assume the roles in
# the other providers.  It uses the credentials of the caller.  It is
# also used to assume the roles required to access remote state in the
# Terraform backend.
provider "aws" {
  default_tags {
    tags = var.tags
  }

  region = var.aws_region
}

# This is the provider that is used to create resources inside the CyHy
# account.
provider "aws" {
  alias = "provisionaccount"
  default_tags {
    tags = var.tags
  }

  profile = "cool-cyhy-provisionaccount"
  region  = var.aws_region
}

# This is the provider that is used to modify resource records in the
# delegated DNS zone where the enrollment hostname lives.  The role it
# assumes is exported by the cool-dns-cyber.dhs.gov root module.
provider "aws" {
  alias = "route53resourcechange"
  assume_role {
    role_arn     = data.terraform_remote_state.dns_cyber_dhs_gov.outputs.route53resourcechange_role.arn
    session_name = local.caller_user_name
  }
  default_tags {
    tags = var.tags
  }

  region = var.aws_region
}
