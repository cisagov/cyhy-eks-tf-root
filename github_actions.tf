# GitHub Actions OIDC federation: lets CI in the application repository
# push images to ECR with short-lived credentials (no stored secrets).

resource "aws_iam_openid_connect_provider" "github" {
  provider = aws.provisionaccount

  client_id_list = ["sts.amazonaws.com"]
  url            = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "github_actions_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      values   = ["sts.amazonaws.com"]
      variable = "token.actions.githubusercontent.com:aud"
    }
    condition {
      test     = "StringLike"
      values   = ["repo:${var.github_repository}:*"]
      variable = "token.actions.githubusercontent.com:sub"
    }
    principals {
      identifiers = [aws_iam_openid_connect_provider.github.arn]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "github_actions_ecr_push" {
  provider = aws.provisionaccount

  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role.json
  description        = "Allows ${var.github_repository} CI to push images to ECR."
  name               = "${var.eks_cluster_name}-ecr-push"
}

data "aws_iam_policy_document" "ecr_push" {
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }
  statement {
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [for r in aws_ecr_repository.enrollment : r.arn]
  }
}

resource "aws_iam_role_policy" "ecr_push" {
  provider = aws.provisionaccount

  name   = "PushEnrollmentImages"
  policy = data.aws_iam_policy_document.ecr_push.json
  role   = aws_iam_role.github_actions_ecr_push.name
}
