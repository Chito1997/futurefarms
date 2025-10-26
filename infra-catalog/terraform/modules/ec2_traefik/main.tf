# Módulo EC2 + Traefik - Instancia con Docker, Traefik y servicios

# Security Group para Traefik (HTTP/HTTPS/SSH)
resource "aws_security_group" "traefik" {
  name        = "${var.app_name}-${var.environment}-traefik-sg"
  description = "Security group for Traefik reverse proxy"
  vpc_id      = var.vpc_id

  # SSH
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
  }

  # HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Traefik Dashboard (opcional, solo para IPs específicas)
  ingress {
    description = "Traefik Dashboard"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.app_name}-${var.environment}-traefik-sg"
    }
  )
}

# Elastic IP para la instancia
resource "aws_eip" "main" {
  domain = "vpc"

  tags = merge(
    var.common_tags,
    {
      Name = "${var.app_name}-${var.environment}-eip"
    }
  )
}

resource "aws_eip_association" "main" {
  instance_id   = aws_instance.main.id
  allocation_id = aws_eip.main.id
}

# User Data script para instalar Docker y Traefik
data "template_file" "user_data" {
  template = file("${path.module}/user_data.sh")

  vars = {
    app_name    = var.app_name
    environment = var.environment
    domain      = var.domain
    email       = var.letsencrypt_email
  }
}

# Instancia EC2
resource "aws_instance" "main" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id
  
  vpc_security_group_ids = [
    aws_security_group.traefik.id,
    var.base_security_group_id
  ]

  user_data = data.template_file.user_data.rendered

  root_block_device {
    volume_type = "gp3"
    volume_size = var.root_volume_size
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"  # Requiere IMDSv2
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.app_name}-${var.environment}-traefik"
      Role = "reverse-proxy"
    }
  )
}
