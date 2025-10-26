variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "AMI ID for Ubuntu 22.04 LTS"
  type        = string
  default     = "ami-0866a3c8686eaeeba"  # Ubuntu 22.04 LTS us-east-1
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "letsencrypt_email" {
  description = "Email for Let's Encrypt certificates"
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "CIDR blocks allowed for SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # CAMBIAR EN PRODUCCIÓN
}

# Opcional - solo si usas Route53
# variable "route53_zone_id" {
#   description = "Route53 Hosted Zone ID"
#   type        = string
# }
