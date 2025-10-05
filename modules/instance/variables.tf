# modules/instance/variables.tf
variable "ami_id" {
  type = string
}
variable "instance_type" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "key_name" {
  type = string
}
variable "ssh_sg_id" {
  type = string
}
variable "instance_sg_id" {
  type = string
}
variable "elb_id" {
  type = string
}
variable "ecr_registry_url" {
  type = string
}
variable "instance_profile_name" {
  type = string
}
variable "aws_region" {
  description = "The AWS region where resources are deployed (needed for ECR login in user_data)."
  type        = string
}
