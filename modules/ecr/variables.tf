# modules/ecr/variables.tf
variable "repository_name" {
  description = "Name for the ECR repository."
  type        = string
}
variable "aws_region" {
  description = "The AWS region."
  type        = string
}
