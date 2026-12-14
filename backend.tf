terraform {
  backend "s3" {
    # The bucket name is deployment-specific (each COOL deployment has
    # its own Terraform account and state bucket), so it is supplied at
    # init time:
    #   terraform init \
    #     -backend-config=<tfvars_repo>/cyhy-enrollment-tf-root/<workspace>.tfconfig
    # where the tfconfig contains a single line like:
    #   bucket = "<terraform_state_bucket>"
    bucket         = ""
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
    key            = "cyhy-enrollment-tf-root/terraform.tfstate"
    profile        = "cool-terraform-backend"
    region         = "us-east-1"
  }
}
