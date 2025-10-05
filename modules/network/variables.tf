# modules/network/variables.tf
variable "aws_region" {
  description = "The AWS region."
  type        = string
}
variable "my_ip" {
  description = "Your public IP address for SSH access."
  type        = string
}
