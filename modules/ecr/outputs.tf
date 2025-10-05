# modules/ecr/outputs.tf
output "repository_url" {
  description = "The full URL of the ECR repository."
  value       = aws_ecr_repository.web_app_repo.repository_url
}
output "instance_profile_name" {
  description = "The name of the IAM Instance Profile for EC2."
  value       = aws_iam_instance_profile.ecr_profile.name
}
