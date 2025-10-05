# modules/ecr/main.tf

# 1. Create ECR Repository
resource "aws_ecr_repository" "web_app_repo" {
  name = var.repository_name
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
}

# 2. Build the Docker image locally
resource "null_resource" "build_docker_image" {
  # Trigger build before push
  depends_on = [aws_ecr_repository.web_app_repo] 
  provisioner "local-exec" {
    # '..' assumes Dockerfile and index.html are in the project root
    command = "docker build -t my-web-app:latest ." 
    interpreter = ["/bin/bash", "-c"]
    working_dir = "${path.module}/../../" # Run command from project root
  }
}

# 3. Push the Docker image to ECR
resource "null_resource" "push_docker_image" {
  depends_on = [
    aws_ecr_repository.web_app_repo, 
    null_resource.build_docker_image
  ]

  provisioner "local-exec" {
    command = <<-EOT
      # Get ECR login password and log in
      aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.web_app_repo.repository_url}
      # Tag the locally built image with the ECR URL
      docker tag my-web-app:latest ${aws_ecr_repository.web_app_repo.repository_url}:latest
      # Push the image
      docker push ${aws_ecr_repository.web_app_repo.repository_url}:latest
    EOT
    interpreter = ["/bin/bash", "-c"]
  }
}

# 4. IAM Role for EC2 to Pull from ECR
resource "aws_iam_role" "ecr_role" {
  name               = "ec2-ecr-access-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecr_policy" {
  role       = aws_iam_role.ecr_role.name
  # Read-only access to ECR is sufficient for pulling
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_instance_profile" "ecr_profile" {
  name = "ec2-ecr-instance-profile"
  role = aws_iam_role.ecr_role.name
}
