# ------------------------------------------------------------------------------
# Retrieve the caller identity for the provider that is used to create
# resources inside the CyHy account.  This is used to determine the CyHy
# account ID.
# ------------------------------------------------------------------------------
data "aws_caller_identity" "cyhy" {
  provider = aws.provisionaccount
}

# ------------------------------------------------------------------------------
# Retrieve the caller identity for the default provider.  This is used
# to name the sessions of the roles assumed in other accounts.
# ------------------------------------------------------------------------------
data "aws_caller_identity" "current" {}

# ------------------------------------------------------------------------------
# Evaluate expressions for use throughout this configuration.
# ------------------------------------------------------------------------------
locals {
  # Extract the user name of the current caller for use as the session
  # name when assuming roles in other accounts.
  caller_user_name = split("/", data.aws_caller_identity.current.arn)[1]

  # Get the CyHy account ID.
  cyhy_account_id = data.aws_caller_identity.cyhy.id

  # The delegated DNS zone where the enrollment hostname lives, as
  # exported by the cool-dns-cyber.dhs.gov root module.
  dns_zone = data.terraform_remote_state.dns_cyber_dhs_gov.outputs.cyber_dhs_gov_zone

  # The fully-qualified hostname where the enrollment form is served.
  enrollment_hostname = format("%s.%s", var.enrollment_hostname_label, trimsuffix(local.dns_zone.name, "."))
}
