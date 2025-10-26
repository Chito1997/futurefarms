output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.main.id
}

output "instance_private_ip" {
  description = "Private IP of the instance"
  value       = aws_instance.main.private_ip
}

output "elastic_ip" {
  description = "Elastic IP address"
  value       = aws_eip.main.public_ip
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.traefik.id
}

output "instance_public_dns" {
  description = "Public DNS of the instance"
  value       = aws_instance.main.public_dns
}
