#!/bin/bash
# Log all output to a temporary file
exec > /tmp/user-data.log 2>&1

echo "Starting user data script..."

# 1. Update packages and install Docker and AWS CLI (needed for ECR login)
sudo dnf update -y
sudo dnf install -y docker aws-cli

# 2. Start Docker
sudo systemctl start docker
sudo systemctl enable docker
# Add the current user (ec2-user) to the docker group (takes effect on next login)
sudo usermod -aG docker ec2-user
sleep 15

# 3. CRITICAL FIX: Explicit ECR Authentication using IAM Role
echo "Authenticating Docker with ECR in ${aws_region}..."

# Get ECR login password and pipe it to docker login
aws ecr get-login-password --region ${aws_region} | sudo docker login --username AWS --password-stdin "${ecr_url}"

if [ $? -ne 0 ]; then
    echo "ERROR: Docker ECR login failed. Check IAM permissions and region."
    exit 1
fi

# 4. Pull and run the container
echo "Attempting to run Docker container from ${ecr_url}:latest"
/usr/bin/docker run -d -p 80:80 "${ecr_url}:latest"

if [ $? -ne 0 ]; then
    echo "ERROR: Docker run failed. Check container logs with 'docker logs <ID>'."
    sudo docker ps -a
    exit 1
fi

echo "User data script finished. Container should be running."
