# Private container registries for the enrollment application images.
# CI (GitHub Actions in cisagov/cyhy-enrollment) pushes via the OIDC
# role in github_actions.tf; Auto Mode nodes pull via the
# AmazonEC2ContainerRegistryPullOnly policy on the node role.

resource "aws_ecr_repository" "enrollment" {
  provider = aws.provisionaccount

  for_each = toset(var.ecr_repository_names)

  encryption_configuration {
    encryption_type = "AES256"
  }
  image_scanning_configuration {
    scan_on_push = true
  }
  image_tag_mutability = "IMMUTABLE"
  name                 = each.value
}

resource "aws_ecr_lifecycle_policy" "enrollment" {
  provider = aws.provisionaccount

  for_each = aws_ecr_repository.enrollment

  policy = jsonencode({
    rules = [
      {
        action = {
          type = "expire"
        }
        description  = "Keep only the most recent images"
        rulePriority = 1
        selection = {
          countNumber = var.ecr_images_to_keep
          countType   = "imageCountMoreThan"
          tagStatus   = "any"
        }
      }
    ]
  })
  repository = each.value.name
}
