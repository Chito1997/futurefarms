variable "zone_id" {
  description = "Route53 Hosted Zone ID"
  type        = string
}

variable "record_name" {
  description = "DNS record name (e.g., stage.rovo-analisis.futurefarms.mx)"
  type        = string
}

variable "elastic_ip" {
  description = "Elastic IP address to point to"
  type        = string
}

variable "ttl" {
  description = "TTL for DNS record"
  type        = number
  default     = 300
}

variable "create_dns_record" {
  description = "Whether to create the DNS record"
  type        = bool
  default     = true
}

variable "create_wildcard" {
  description = "Whether to create wildcard DNS record"
  type        = bool
  default     = true
}
