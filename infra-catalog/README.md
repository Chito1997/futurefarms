# 🏗️ Infra-Catalog - Infraestructura como Código

Monorepo de infraestructura para proyectos Future Farms usando Terraform + Docker + Traefik.

## 📁 Estructura

```
infra-catalog/
├── terraform/
│   ├── modules/          # Módulos reutilizables
│   │   ├── vpc/         # Red VPC + Subnet + IGW
│   │   ├── ec2_traefik/ # EC2 + Traefik + Docker
│   │   └── dns_record/  # Registros Route53
│   └── envs/            # Entornos específicos
│       ├── stage/       # Stage environment
│       └── prod/        # Production environment
├── templates/compose/   # Templates de servicios Docker
│   ├── base-traefik.yml
│   ├── svc-frontend.yml
│   ├── svc-fastapi.yml
│   ├── svc-mysql.yml
│   ├── svc-n8n.yml
│   └── svc-emqx.yml
└── bundles/             # Stacks completos
    ├── web-fullstack.yml
    └── .env.example
```

## 🚀 Quick Start - Desplegar Stage

### 1. Configurar credenciales AWS

```bash
export AWS_ACCESS_KEY_ID="tu-access-key"
export AWS_SECRET_ACCESS_KEY="tu-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

### 2. Inicializar Terraform

```bash
cd terraform/envs/stage
terraform init
```

### 3. Revisar y ajustar variables

Edita `terraform.tfvars`:
```hcl
letsencrypt_email = "tu-email@example.com"
instance_type = "t3.micro"
```

### 4. Planear y aplicar

```bash
# Ver qué se va a crear
terraform plan

# Crear infraestructura
terraform apply
```

### 5. Conectar al servidor

```bash
# El output te dará el comando SSH
ssh ubuntu@<ELASTIC_IP>
```

### 6. Verificar Traefik

```bash
# En el servidor
cd /opt/stack
docker compose logs -f traefik
```

## 🐳 Desplegar Servicios

### Opción A: Stack Completo (Recomendado)

```bash
# En el servidor
cd /opt/stack

# Copiar el bundle completo
cat > docker-compose.yml << 'EOF'
# Pega el contenido de bundles/web-fullstack.yml
EOF

# Crear archivo .env
cp bundles/.env.example .env
nano .env  # Edita las variables

# Iniciar todos los servicios
docker compose up -d
```

### Opción B: Servicios Individuales

Agrega servicios uno por uno copiando desde `templates/compose/`:

```bash
# Ejemplo: agregar solo frontend + API
# Combina base-traefik.yml + svc-frontend.yml + svc-fastapi.yml + svc-mysql.yml
```

## 🌐 URLs de Servicios

Después del despliegue, tendrás:

```
https://traefik.stage.rovo-analisis.futurefarms.mx  # Dashboard Traefik
https://app.stage.rovo-analisis.futurefarms.mx      # Frontend
https://api.stage.rovo-analisis.futurefarms.mx      # API
https://n8n.stage.rovo-analisis.futurefarms.mx      # n8n
https://mqtt.stage.rovo-analisis.futurefarms.mx     # EMQX (si lo usas)
```

## 📦 Agregar Nueva App

### 1. Crear nueva infraestructura

```bash
# Copiar el environment stage
cp -r terraform/envs/stage terraform/envs/nueva-app-stage

# Editar variables
cd terraform/envs/nueva-app-stage
nano main.tf  # Cambiar app_name = "nueva-app"

terraform init
terraform apply
```

### 2. Configurar DNS

Apunta tus subdominios a la nueva Elastic IP.

### 3. Desplegar servicios

Usa los mismos templates/bundles ajustando variables de entorno.

## 🔧 Agregar Nuevo Servicio a App Existente

### Ejemplo: Agregar EMQX a rovo-analisis

```bash
# En el servidor
cd /opt/stack

# Editar docker-compose.yml y agregar el servicio de templates/compose/svc-emqx.yml

# Actualizar servicios
docker compose up -d
```

Los cambios se aplican automáticamente, Traefik detecta las nuevas labels.

## 🏭 Patrón de Despliegue

### EC2 + Traefik + Docker Compose

```
Internet
   ↓
Traefik (80/443)
   ↓
┌─────────────────────────────┐
│  app.*  →  frontend:80      │
│  api.*  →  api:8000         │
│  n8n.*  →  n8n:5678         │
│  mqtt.* →  emqx:18083       │
└─────────────────────────────┘
```

### Ventajas:

- ✅ TLS automático con Let's Encrypt
- ✅ Routing basado en subdominios
- ✅ Fácil de escalar servicio por servicio
- ✅ Migración sencilla a ECS/EKS cuando sea necesario

## 📚 Módulos Terraform

### vpc

Crea VPC con subnet público, IGW, route table y security group base.

**Variables:**
- `vpc_cidr` - CIDR de la VPC (default: 10.0.0.0/16)
- `public_subnet_cidr` - CIDR del subnet (default: 10.0.1.0/24)
- `availability_zone` - AZ para el subnet

**Outputs:**
- `vpc_id` - ID de la VPC
- `public_subnet_id` - ID del subnet público
- `base_security_group_id` - ID del SG base

### ec2_traefik

Crea EC2 con Docker, Traefik, Elastic IP y security groups.

**Variables:**
- `ami_id` - AMI de Ubuntu
- `instance_type` - Tipo de instancia (default: t3.micro)
- `domain` - Dominio base
- `letsencrypt_email` - Email para certificados

**Outputs:**
- `instance_id` - ID de la instancia
- `elastic_ip` - IP pública elástica

### dns_record

Crea registros A y wildcard en Route53.

**Variables:**
- `zone_id` - ID de la zona Route53
- `record_name` - Nombre del registro
- `elastic_ip` - IP a la que apuntar

## 🔒 Seguridad

### Producción

1. **SSH**: Restringe `ssh_allowed_cidrs` a tu IP
2. **Traefik Dashboard**: Agrega autenticación básica
3. **Secrets**: Usa AWS SSM Parameter Store o Secrets Manager
4. **Remote State**: Configura S3 + DynamoDB para tfstate

### Ejemplo: Remote State

```hcl
# terraform/envs/prod/backend.tf
terraform {
  backend "s3" {
    bucket         = "futurefarms-terraform-state"
    key            = "rovo-analisis/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
```

## 🚢 CI/CD con Bitbucket Pipelines

### Repos Polirepo (Recomendado)

```
rovo-analisis-frontend/    # Vue + Dockerfile + bitbucket-pipelines.yml
rovo-analisis-api-fast/    # FastAPI + Dockerfile + bitbucket-pipelines.yml
rovo-analisis-n8n/         # Configuración n8n
infra-catalog/             # Este repo
```

### Pipeline Ejemplo

```yaml
# bitbucket-pipelines.yml en repo de frontend
pipelines:
  branches:
    main:
      - step:
          name: Build & Push
          script:
            - docker build -t ghcr.io/org/rovo-frontend:$BITBUCKET_COMMIT .
            - docker push ghcr.io/org/rovo-frontend:$BITBUCKET_COMMIT
            - docker tag ghcr.io/org/rovo-frontend:$BITBUCKET_COMMIT ghcr.io/org/rovo-frontend:latest
            - docker push ghcr.io/org/rovo-frontend:latest
      
      - step:
          name: Deploy to Stage
          script:
            - pipe: atlassian/aws-ssm-run-command:1.0.0
              variables:
                AWS_DEFAULT_REGION: 'us-east-1'
                INSTANCE_ID: 'i-xxxxx'
                COMMANDS: 'cd /opt/stack && docker compose pull frontend && docker compose up -d frontend'
```

## 📖 Comandos Útiles

### Terraform

```bash
# Formatear código
terraform fmt -recursive

# Validar
terraform validate

# Ver estado
terraform show

# Listar recursos
terraform state list

# Outputs
terraform output

# Destruir todo
terraform destroy
```

### Docker en Servidor

```bash
# Ver servicios
docker compose ps

# Logs
docker compose logs -f [servicio]

# Reiniciar servicio
docker compose restart [servicio]

# Actualizar imágenes
docker compose pull
docker compose up -d

# Limpiar
docker system prune -a
```

## 🆘 Troubleshooting

### Terraform falla con permisos

Ver archivo `terraform-project/PERMISOS_IAM.md` para políticas necesarias.

### Certificados SSL no se generan

1. Verifica que los DNS apunten correctamente a la IP
2. Revisa logs: `docker compose logs traefik`
3. Asegúrate que puertos 80/443 estén abiertos en Security Group

### Servicio no responde

1. Verificar que el contenedor esté corriendo: `docker ps`
2. Ver logs: `docker logs [container]`
3. Verificar labels de Traefik: `docker inspect [container]`

## 📝 Próximos Pasos

1. ✅ Despliega stage con Terraform
2. ✅ Configura DNS (manual o con Route53 module)
3. ✅ Despliega servicios con docker compose
4. ⬜ Configura remote state (S3 + DynamoDB)
5. ⬜ Implementa CI/CD pipelines
6. ⬜ Replica para producción
7. ⬜ Migra a ECS/EKS cuando necesites autoescaling

## 🤝 Contribuir

Este es un catálogo vivo. Agrega módulos, templates y bundles según necesites.

## 📄 Licencia

Propiedad de Future Farms © 2025
