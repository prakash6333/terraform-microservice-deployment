# main.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    # Required for local key generation
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    # Required for local file output
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
    # Required for executing docker commands
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# --- SSH Key Generation and Storage ---
resource "tls_private_key" "my_ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "ssh_private_key" {
  content  = tls_private_key.my_ssh_key.private_key_pem
  filename = var.ssh_key_path
  file_permission = "0600"
}

resource "aws_key_pair" "generated_key_pair" {
  key_name   = "my-instance-key"
  public_key = tls_private_key.my_ssh_key.public_key_openssh
}

# --- Module Orchestration ---
module "network" {
  source = "./modules/network"
  aws_region = var.aws_region
  my_ip = var.my_ip
}

module "ecr" {
  source = "./modules/ecr"
  repository_name = "my-web-app-repo"
  aws_region = var.aws_region
}

module "instance" {
  source = "./modules/instance"
  ami_id = var.ami_id
  instance_type = var.instance_type
  key_name = aws_key_pair.generated_key_pair.key_name
  
  # Networking inputs
  vpc_id = module.network.vpc_id
  subnet_id = module.network.public_subnet_id
  ssh_sg_id = module.network.ssh_sg_id
  instance_sg_id = module.network.instance_sg_id
  elb_id = module.network.elb_id
  aws_region = data.aws_region.current.name

  # Container/IAM inputs
  ecr_registry_url = module.ecr.repository_url
  instance_profile_name = module.ecr.instance_profile_name
}
data "aws_region" "current" {}
