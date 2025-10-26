# Módulo DNS - Crea registros A en Route53 apuntando a la IP elástica

resource "aws_route53_record" "main" {
  count   = var.create_dns_record ? 1 : 0
  zone_id = var.zone_id
  name    = var.record_name
  type    = "A"
  ttl     = var.ttl
  records = [var.elastic_ip]
}

# Wildcard para subdominios (app, api, n8n, etc.)
resource "aws_route53_record" "wildcard" {
  count   = var.create_wildcard ? 1 : 0
  zone_id = var.zone_id
  name    = "*.${var.record_name}"
  type    = "A"
  ttl     = var.ttl
  records = [var.elastic_ip]
}
