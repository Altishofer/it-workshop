output "state_bucket" {
  description = "Bucket that holds the state of the test and prod stages."
  value       = aws_s3_bucket.state.bucket
}

output "deploy_role_arns" {
  description = "Role that GitHub Actions assumes, per stage."
  value       = { for stage, role in aws_iam_role.deploy : stage => role.arn }
}

output "ecr_repository" {
  value = aws_ecr_repository.api.name
}

output "next_steps" {
  description = "Commands to run next, in this order."
  value       = <<-EOT
    # 1. Tell GitHub which roles to use (run in the repository root):
    gh variable set AWS_ROLE_ARN --env test --body "${aws_iam_role.deploy["test"].arn}"
    gh variable set AWS_ROLE_ARN --env prod --body "${aws_iam_role.deploy["prod"].arn}"
    gh variable set ECR_REPOSITORY --body "${aws_ecr_repository.api.name}"

    # 2. From the repository root, connect each stage to the state bucket, then plan and apply it:
    cd infra/envs/test && terraform init -backend-config="bucket=${aws_s3_bucket.state.bucket}"
    cd infra/envs/prod && terraform init -backend-config="bucket=${aws_s3_bucket.state.bucket}"
  EOT
}
