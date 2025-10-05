# variables.tf
variable "aws_region" {
  description = "The AWS region to deploy resources."
  type        = string
}

variable "ami_id" {
  description = "The AMI ID for the EC2 instance (Amazon Linux 2)."
  type        = string
  default     = "ami-03c4f11b50838ab5d" # Check for a valid AMI in your region
}

variable "instance_type" {
  description = "The instance type for the EC2 instance."
  type        = string
  default     = "t2.micro"
}

variable "my_ip" {
  description = "Your public IP address for SSH access. (e.g., x.x.x.x/32)"
  type        = string
  # IMPORTANT: REPLACE THIS WITH YOUR CURRENT PUBLIC IP ADDRESS FOR SSH ACCESS
  default     = "54.163.203.81/32" 
}

variable "ssh_key_path" {
  description = "Path to save the generated SSH private key."
  type        = string
  default     = "./my-ssh-key.pem"
}
