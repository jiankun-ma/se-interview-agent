output "node_public_ips" {
  description = "Public IPs for SSH access"
  value = {
    for node_name, instance in aws_instance.interview : node_name => instance.public_ip
  }
}

output "node_private_ips" {
  description = "Private IPs for cluster communication"
  value = {
    for node_name, instance in aws_instance.interview : node_name => instance.private_ip
  }
}

output "ssh_examples" {
  description = "Ready-to-copy SSH commands"
  value = {
    for node_name, instance in aws_instance.interview : node_name => "ssh -i ${path.module}/${var.ssh_private_key_path} ${var.candidate_user}@${instance.public_ip}"
  }
}

output "ssh_private_key_path" {
  description = "Generated private key path on the local machine"
  value       = local_sensitive_file.private_key.filename
}

output "detected_admin_cidr_blocks" {
  description = "CIDR blocks used for SSH access"
  value       = local.admin_cidr_blocks
}

output "vpc_id" {
  description = "Terraform-created VPC ID"
  value       = aws_vpc.interview.id
}