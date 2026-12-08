output "url" {
  description = "Public HTTPS address of the stage."
  value       = "https://${aws_cloudfront_distribution.main.domain_name}"
}

output "github_variables" {
  description = "Commands that tell the GitHub environment where to deploy."
  value       = <<-EOT
    gh variable set ECS_CLUSTER --env ${var.stage} --body "${aws_ecs_cluster.main.name}"
    gh variable set ECS_SERVICE --env ${var.stage} --body "${aws_ecs_service.api.name}"
    gh variable set SITE_BUCKET --env ${var.stage} --body "${aws_s3_bucket.site.bucket}"
    gh variable set CLOUDFRONT_DISTRIBUTION_ID --env ${var.stage} --body "${aws_cloudfront_distribution.main.id}"
  EOT
}
