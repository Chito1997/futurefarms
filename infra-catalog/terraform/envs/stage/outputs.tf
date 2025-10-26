output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "instance_id" {
  description = "EC2 Instance ID"
  value       = module.ec2_traefik.instance_id
}

output "elastic_ip" {
  description = "Elastic IP address"
  value       = module.ec2_traefik.elastic_ip
}

output "ssh_command" {
  description = "SSH command to connect"
  value       = "ssh ubuntu@${module.ec2_traefik.elastic_ip}"
}

output "traefik_dashboard" {
  description = "Traefik dashboard URL"
  value       = "https://traefik.stage.rovo-analisis.futurefarms.mx"
}

output "application_urls" {
  description = "Application URLs"
  value = {
    frontend = "https://app.stage.rovo-analisis.futurefarms.mx"
    api      = "https://api.stage.rovo-analisis.futurefarms.mx"
    n8n      = "https://n8n.stage.rovo-analisis.futurefarms.mx"
  }
}

output "next_steps" {
  description = "Next steps after deployment"
  value = <<-EOT
    ✅ Infrastructure deployed successfully!
    
    1. SSH into server:
       ssh ubuntu@${module.ec2_traefik.elastic_ip}
    
    2. Check Traefik logs:
       docker compose logs -f traefik
    
    3. Add your services to /opt/stack/docker-compose.yml
    
    4. Deploy services:
       docker compose up -d
    
    5. Configure DNS (if not using Route53 module):
       Point these to ${module.ec2_traefik.elastic_ip}:
       - *.stage.rovo-analisis.futurefarms.mx
  EOT
}
