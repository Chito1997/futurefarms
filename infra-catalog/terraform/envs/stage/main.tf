# Environment STAGE - rovo-analisis
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Descomentar cuando quieras usar remote state
  # backend "s3" {
  #   bucket         = "futurefarms-terraform-state"
  #   key            = "rovo-analisis/stage/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-state-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = local.common_tags
  }
}

locals {
  app_name    = "rovo-analisis"
  environment = "stage"
  domain      = "futurefarms.mx"
  
  common_tags = {
    Project     = local.app_name
    Environment = local.environment
    ManagedBy   = "Terraform"
    Owner       = "DevOps"
  }
}

# Módulo VPC
module "vpc" {
  source = "../../modules/vpc"

  app_name          = local.app_name
  environment       = local.environment
  vpc_cidr          = "10.10.0.0/16"
  public_subnet_cidr = "10.10.1.0/24"
  availability_zone = "${var.aws_region}a"
  common_tags       = local.common_tags
}

# Módulo EC2 + Traefik
module "ec2_traefik" {
  source = "../../modules/ec2_traefik"

  app_name               = local.app_name
  environment            = local.environment
  vpc_id                 = module.vpc.vpc_id
  subnet_id              = module.vpc.public_subnet_id
  base_security_group_id = module.vpc.base_security_group_id
  
  ami_id           = var.ami_id
  instance_type    = var.instance_type
  root_volume_size = 30
  
  domain              = local.domain
  letsencrypt_email   = var.letsencrypt_email
  ssh_allowed_cidrs   = var.ssh_allowed_cidrs
  
  common_tags = local.common_tags
}

# Módulo DNS (opcional - comentar si no tienes Route53 configurado)
# module "dns" {
#   source = "../../modules/dns_record"
#
#   zone_id       = var.route53_zone_id
#   record_name   = "${local.environment}.${local.app_name}.${local.domain}"
#   elastic_ip    = module.ec2_traefik.elastic_ip
#   create_wildcard = true
# }
