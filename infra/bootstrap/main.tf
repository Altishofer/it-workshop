# Shared, long-lived pieces used by both stages:
# the Terraform state bucket, GitHub's login to AWS (OIDC), one deploy role per stage,
# the image registry (ECR) and a budget alert.

data "aws_caller_identity" "current" {}

# The SSO role of whoever runs this bootstrap (the facilitator).
data "aws_iam_session_context" "facilitator" {
  arn = data.aws_caller_identity.current.arn
}

locals {
  account_id = data.aws_caller_identity.current.account_id
  stages     = toset(["test", "prod"])
}

# ---------------------------------------------------------------- state bucket

resource "aws_s3_bucket" "state" {
  bucket        = "todo-tfstate-${local.account_id}"
  force_destroy = true # the teardown in session 10 removes it with all versions
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

data "aws_iam_policy_document" "state" {
  statement {
    sid       = "DenyWithoutTls"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.state.arn, "${aws_s3_bucket.state.arn}/*"]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  statement {
    sid       = "OnlyFacilitatorAndDeployRoles"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.state.arn, "${aws_s3_bucket.state.arn}/*"]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "ArnNotEquals"
      variable = "aws:PrincipalArn"
      values = concat(
        [
          data.aws_iam_session_context.facilitator.issuer_arn,
          "arn:aws:iam::${local.account_id}:root",
        ],
        [for role in aws_iam_role.deploy : role.arn],
      )
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket     = aws_s3_bucket.state.id
  policy     = data.aws_iam_policy_document.state.json
  depends_on = [aws_s3_bucket_public_access_block.state]
}

# ---------------------------------------------------------------- GitHub login (OIDC)

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "deploy_trust" {
  for_each = local.stages

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    # Only a job that runs in this repository's "test" (or "prod") environment.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:environment:${each.key}"]
    }
  }
}

# The permissions of each deploy role are attached by its stage (infra/modules/todo/iam.tf),
# because only the stage knows its own service, bucket and CDN.
resource "aws_iam_role" "deploy" {
  for_each             = local.stages
  name                 = "todo-deploy-${each.key}"
  description          = "GitHub Actions deploys the todo app to the ${each.key} stage"
  assume_role_policy   = data.aws_iam_policy_document.deploy_trust[each.key].json
  max_session_duration = 3600
}

# ---------------------------------------------------------------- image registry

resource "aws_ecr_repository" "api" {
  name                 = "todo-api"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "KMS"
  }
}

resource "aws_ecr_lifecycle_policy" "api" {
  repository = aws_ecr_repository.api.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the 30 newest images"
      selection    = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 30 }
      action       = { type = "expire" }
    }]
  })
}

# ---------------------------------------------------------------- cost alert

resource "aws_budgets_budget" "course" {
  name         = "it-workshop"
  budget_type  = "COST"
  limit_amount = tostring(var.budget_limit_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.budget_email]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.budget_email]
  }
}

# ---------------------------------------------------------------- teardown guard

# Destroying the bootstrap while a stage still exists would orphan that stage: its state
# and its deploy role would be gone. This guard is destroyed first and refuses while the
# test or prod state still lists resources (planned failure of session 10).
resource "terraform_data" "teardown_guard" {
  input = aws_s3_bucket.state.bucket

  provisioner "local-exec" {
    when    = destroy
    command = "${path.module}/../../scripts/check-stages-destroyed.sh ${self.input}"
  }

  depends_on = [
    aws_s3_bucket_policy.state,
    aws_s3_bucket_versioning.state,
    aws_s3_bucket_server_side_encryption_configuration.state,
    aws_s3_bucket_ownership_controls.state,
    aws_iam_role.deploy,
    aws_ecr_lifecycle_policy.api,
    aws_budgets_budget.course,
  ]
}
