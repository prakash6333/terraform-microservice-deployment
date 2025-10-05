# modules/network/main.tf

# 1. VPC and Networking
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = { Name = "microservice-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  # Use a single AZ for simplicity with a single subnet
  availability_zone       = "${var.aws_region}a" 
  map_public_ip_on_launch = true
  tags = { Name = "public-subnet" }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "microservice-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = { Name = "public-route-table" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# 2. Security Groups

# SG for SSH access (restricted to your IP)
resource "aws_security_group" "ssh_sg" {
  vpc_id = aws_vpc.main.id
  name   = "ssh-access-sg"
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip] # SSH only from your specified IP
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# SG for the Load Balancer (accessible from the internet)
resource "aws_security_group" "elb_sg" {
  vpc_id = aws_vpc.main.id
  name   = "elb-internet-access-sg"
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # HTTP access from anywhere
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# SG for the EC2 Instance (only accessible from the ELB and SSH SG)
resource "aws_security_group" "instance_sg" {
  vpc_id = aws_vpc.main.id
  name   = "instance-internal-sg"
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.elb_sg.id] # HTTP only from the ELB
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. Classic Load Balancer (ELB)
resource "aws_elb" "web_lb" {
  name = "web-classic-lb"
  subnets = [aws_subnet.public.id]
  security_groups = [aws_security_group.elb_sg.id]

  # Listener for external traffic (HTTP 80 -> HTTP 80 on instance)
  listener {
    instance_port     = 80
    instance_protocol = "http"
    lb_port           = 80
    lb_protocol       = "http"
  }

  # Basic Health Check
  health_check {
    target              = "HTTP:80/"
    interval            = 30
    timeout             = 5
    unhealthy_threshold = 2
    healthy_threshold   = 2
  }
  
  # Ensure the ELB waits for the instance to be ready
  cross_zone_load_balancing = true
  idle_timeout = 60
  
  tags = {
    Name = "Web-ELB"
  }
}
