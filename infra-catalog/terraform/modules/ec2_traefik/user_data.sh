#!/bin/bash
set -e

# User Data Script - Instala Docker, Docker Compose y configura Traefik
# Variables inyectadas por Terraform:
# ${app_name}, ${environment}, ${domain}, ${email}

echo "=== Iniciando configuración de servidor ==="
echo "App: ${app_name}"
echo "Environment: ${environment}"
echo "Domain: ${domain}"

# Actualizar sistema
apt-get update -y
apt-get upgrade -y

# Instalar dependencias
apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    git \
    htop

# Instalar Docker
echo "=== Instalando Docker ==="
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
rm get-docker.sh

# Habilitar Docker
systemctl enable docker
systemctl start docker

# Agregar usuario ubuntu al grupo docker
usermod -aG docker ubuntu

# Crear estructura de directorios
mkdir -p /opt/stack/{traefik,config,certs}
mkdir -p /opt/stack/traefik/{conf,certs}

# Crear red Docker para Traefik
docker network create traefik-public || true

# Crear archivo de configuración de Traefik
cat > /opt/stack/traefik/traefik.yml <<'EOF'
# Traefik static configuration
global:
  checkNewVersion: true
  sendAnonymousUsage: false

api:
  dashboard: true
  insecure: false  # Dashboard solo via HTTPS

entryPoints:
  web:
    address: ":80"
    http:
      redirections:
        entryPoint:
          to: websecure
          scheme: https
          permanent: true

  websecure:
    address: ":443"
    http:
      tls:
        certResolver: letsencrypt

certificatesResolvers:
  letsencrypt:
    acme:
      email: ${email}
      storage: /certs/acme.json
      # Usa HTTP-01 challenge (más simple para empezar)
      httpChallenge:
        entryPoint: web
      # Para usar DNS-01 con Route53, descomenta y configura:
      # dnsChallenge:
      #   provider: route53
      #   delayBeforeCheck: 0

providers:
  docker:
    endpoint: "unix:///var/run/docker.sock"
    exposedByDefault: false
    network: traefik-public

log:
  level: INFO

accessLog: {}
EOF

# Crear archivo acme.json para certificados
touch /opt/stack/traefik/certs/acme.json
chmod 600 /opt/stack/traefik/certs/acme.json

# Crear docker-compose.yml inicial con solo Traefik
cat > /opt/stack/docker-compose.yml <<'COMPOSE'
version: '3.8'

networks:
  traefik-public:
    external: true

services:
  traefik:
    image: traefik:v3.2
    container_name: traefik
    restart: unless-stopped
    security_opt:
      - no-new-privileges:true
    networks:
      - traefik-public
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - /opt/stack/traefik/traefik.yml:/traefik.yml:ro
      - /opt/stack/traefik/certs:/certs
    labels:
      - "traefik.enable=true"
      # Dashboard
      - "traefik.http.routers.dashboard.rule=Host(\`traefik.${environment}.${app_name}.${domain}\`)"
      - "traefik.http.routers.dashboard.service=api@internal"
      - "traefik.http.routers.dashboard.entrypoints=websecure"
      - "traefik.http.routers.dashboard.tls.certresolver=letsencrypt"
      # Middleware de autenticación básica (genera tu password con: htpasswd -nb admin password)
      # - "traefik.http.routers.dashboard.middlewares=dashboard-auth"
      # - "traefik.http.middlewares.dashboard-auth.basicauth.users=admin:$$apr1$$... "
COMPOSE

# Iniciar Traefik
cd /opt/stack
docker compose up -d

echo "=== Configuración completada ==="
echo "Traefik está corriendo en:"
echo "  - HTTP:  http://$(curl -s ifconfig.me)"
echo "  - HTTPS: https://$(curl -s ifconfig.me)"
echo ""
echo "Archivos en:"
echo "  - /opt/stack/docker-compose.yml"
echo "  - /opt/stack/traefik/traefik.yml"
echo ""
echo "Para ver logs: docker compose logs -f traefik"
echo "Para agregar servicios: edita /opt/stack/docker-compose.yml y ejecuta 'docker compose up -d'"
