# modules/network/outputs.tf
output "vpc_id" {
  description = "The ID of the VPC."
  value       = aws_vpc.main.id
}
output "public_subnet_id" {
  description = "The ID of the public subnet."
  value       = aws_subnet.public.id
}
output "ssh_sg_id" {
  description = "The ID of the SSH Security Group."
  value       = aws_security_group.ssh_sg.id
}
output "instance_sg_id" {
  description = "The ID of the Instance Security Group."
  value       = aws_security_group.instance_sg.id
}
output "elb_id" {
  description = "The ID of the Classic Load Balancer."
  value       = aws_elb.web_lb.id
}
output "load_balancer_dns" {
  description = "The DNS name of the Classic Load Balancer."
  value       = aws_elb.web_lb.dns_name
}
