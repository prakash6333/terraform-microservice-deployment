# modules/instance/main.tf
resource "aws_instance" "web_server" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = var.key_name
  associate_public_ip_address = true
  iam_instance_profile        = var.instance_profile_name
  # Attach SSH SG (for user access) and Instance SG (for ELB access)
  vpc_security_group_ids      = [var.instance_sg_id, var.ssh_sg_id] 
  
  # Pass the ECR URL to the user_data script
  user_data = templatefile("${path.module}/../../scripts/userdata.sh", {
    ecr_url = var.ecr_registry_url
    aws_region = var.aws_region # Ensure this variable is defined and passed
  })
  
  tags = { Name = "Web-Server-Instance" }
}

# Attach the instance to the Classic Load Balancer
resource "aws_elb_attachment" "web_lb_attachment" {
  elb      = var.elb_id
  instance = aws_instance.web_server.id
}
