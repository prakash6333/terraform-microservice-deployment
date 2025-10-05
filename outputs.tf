# outputs.tf
output "load_balancer_dns" {
  description = "The DNS name of the Classic Load Balancer."
  value       = module.network.load_balancer_dns
}

output "ssh_private_key_file" {
  description = "Path to the generated SSH private key."
  value       = var.ssh_key_path
}
