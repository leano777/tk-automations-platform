# N8N Cloud Hosting Guide

## Overview

Cloud hosting provides a middle ground between self-hosting complexity and managed service limitations. You get more control than N8N Cloud while avoiding local infrastructure management.

## Cloud Hosting Options

### Option 1: N8N Cloud (Official SaaS) ⭐ **Recommended for Quick Start**

**Pros:**
- ✅ Zero setup - ready in minutes
- ✅ Automatic updates and security
- ✅ Built-in monitoring and scaling
- ✅ Professional support
- ✅ SSL, backups, and reliability included

**Cons:**
- ❌ Monthly cost ($20+/month)
- ❌ Limited customization
- ❌ Vendor lock-in
- ❌ Less control over infrastructure

**Pricing:**
- **Starter**: $20/month (5,000 executions)
- **Pro**: $50/month (25,000 executions)
- **Enterprise**: Custom pricing

**Best for:** Teams wanting to focus on workflows, not infrastructure

---

### Option 2: AWS/Azure/GCP Deployment 🚀 **Best for Production**

#### AWS Deployment Options

**A) AWS EC2 + RDS**
```bash
# Launch EC2 instance (t3.medium recommended)
# Set up RDS PostgreSQL database
# Deploy N8N with Docker or native
```

**Cost estimate:** $50-150/month depending on usage

**B) AWS ECS Fargate**
```yaml
# Serverless containers
# Auto-scaling
# Pay-per-use pricing
```

**C) AWS App Runner** (Simplest)
```yaml
# Fully managed container service
# Automatic scaling
# Simple deployment from Docker image
```

#### Azure Container Instances
```bash
# Quick container deployment
# Managed PostgreSQL database
# Azure AD integration
```

#### Google Cloud Run
```bash
# Serverless container platform
# Pay-per-request model
# Automatic scaling to zero
```

---

### Option 3: VPS Providers 💰 **Best Value**

#### DigitalOcean Droplets
- **Basic**: $6/month (1GB RAM, 1 vCPU)
- **Production**: $24/month (4GB RAM, 2 vCPU)
- **High Performance**: $48/month (8GB RAM, 4 vCPU)

#### Linode
- **Nanode**: $5/month (1GB RAM, 1 vCPU)
- **Shared**: $12/month (2GB RAM, 1 vCPU)
- **Dedicated**: $24/month (4GB RAM, 2 vCPU)

#### Vultr
- **Cloud Compute**: $6/month (1GB RAM, 1 vCPU)
- **High Frequency**: $12/month (2GB RAM, 1 vCPU)

#### Hetzner
- **CPX11**: €4.51/month (2GB RAM, 1 vCPU)
- **CPX21**: €8.21/month (4GB RAM, 2 vCPU)

---

### Option 4: Railway/Render/Fly.io 🌟 **Developer Friendly**

#### Railway
```yaml
# Deploy from GitHub
# Automatic HTTPS
# Built-in databases
# $5-20/month typical usage
```

#### Render
```yaml
# Free tier available
# Auto-deploy from Git
# Managed PostgreSQL
# $7-25/month for production
```

#### Fly.io
```yaml
# Global edge deployment
# Docker-based
# Pay-per-use
# $0-30/month typical
```

---

## Cloud Deployment Guide

### Quick Deploy to Railway (Easiest)

1. **Fork N8N Repository**
   ```bash
   git clone https://github.com/n8n-io/n8n.git
   cd n8n
   ```

2. **Create railway.json**
   ```json
   {
     "build": {
       "builder": "DOCKERFILE"
     },
     "deploy": {
       "restartPolicyType": "ON_FAILURE",
       "restartPolicyMaxRetries": 10
     }
   }
   ```

3. **Deploy via Railway Dashboard**
   - Connect GitHub repository
   - Add PostgreSQL database
   - Set environment variables
   - Deploy automatically

### AWS EC2 Deployment

#### 1. Launch EC2 Instance
```bash
# Choose Ubuntu 20.04 LTS
# Instance type: t3.medium (2 vCPU, 4GB RAM)
# Security group: Allow ports 22, 80, 443, 5678
```

#### 2. Setup Script
```bash
#!/bin/bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker ubuntu

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Clone your N8N setup
git clone <your-n8n-repo>
cd n8n-workflows

# Configure environment
cp .env.example .env
# Edit .env with production values

# Start services
docker-compose up -d

# Setup SSL with Let's Encrypt
sudo apt install certbot
sudo certbot --nginx -d your-domain.com
```

#### 3. RDS PostgreSQL Setup
```bash
# Create RDS PostgreSQL instance
# Update .env with RDS connection details
DB_POSTGRESDB_HOST=your-rds-endpoint.amazonaws.com
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n_user
DB_POSTGRESDB_PASSWORD=your-secure-password
```

### DigitalOcean One-Click Deploy

#### 1. Create Droplet
```bash
# Use Docker One-Click App
# Size: 4GB RAM, 2 vCPU ($24/month)
# Add domain and firewall
```

#### 2. Deploy Script
```bash
# SSH to droplet
ssh root@your-droplet-ip

# Clone and deploy
git clone <your-repo>
cd n8n-workflows
./setup-production.sh
```

### Azure Container Instances

#### 1. Create Resource Group
```bash
az group create --name n8n-rg --location eastus
```

#### 2. Create PostgreSQL Database
```bash
az postgres flexible-server create \
  --resource-group n8n-rg \
  --name n8n-postgres \
  --admin-user n8n_user \
  --admin-password YourSecurePassword123! \
  --sku-name Standard_B1ms
```

#### 3. Deploy N8N Container
```bash
az container create \
  --resource-group n8n-rg \
  --name n8n-instance \
  --image docker.n8n.io/n8nio/n8n:latest \
  --dns-name-label your-n8n-app \
  --ports 5678 \
  --environment-variables \
    DB_TYPE=postgresdb \
    DB_POSTGRESDB_HOST=n8n-postgres.postgres.database.azure.com \
    DB_POSTGRESDB_DATABASE=postgres \
    DB_POSTGRESDB_USER=n8n_user \
    DB_POSTGRESDB_PASSWORD=YourSecurePassword123! \
    N8N_ENCRYPTION_KEY=your-32-character-key
```

## Cost Comparison

### Monthly Costs (Production-Ready Setup)

| Provider | Instance | Database | Total | Features |
|----------|----------|----------|-------|----------|
| **N8N Cloud** | - | - | $50+ | Fully managed, support |
| **AWS** | $25 (t3.medium) | $15 (RDS micro) | $40+ | Enterprise features |
| **Azure** | $30 (B2s) | $20 (Basic) | $50+ | AD integration |
| **DigitalOcean** | $24 (4GB) | $15 (managed DB) | $39 | Simple, reliable |
| **Railway** | $20 | $5 | $25 | Developer-friendly |
| **Render** | $25 | $7 | $32 | Auto-scaling |
| **Hetzner** | $8 | $10 | $18 | Best value |

### Traffic/Usage Scaling

| Monthly Executions | Recommended | Cost Range |
|-------------------|-------------|------------|
| **< 10K** | Railway/Render | $10-25 |
| **10K-50K** | DigitalOcean VPS | $25-50 |
| **50K-200K** | AWS/Azure | $50-150 |
| **200K+** | AWS/Azure + CDN | $150+ |

## Migration from Your Docker Setup

### 1. Prepare Cloud Environment
```bash
# Choose your cloud provider
# Set up database (PostgreSQL)
# Configure networking and security
```

### 2. Export Current Data
```bash
# Export workflows from current N8N
# Backup PostgreSQL database
docker-compose exec postgres pg_dump -U n8n_user automation > backup.sql
```

### 3. Deploy to Cloud
```bash
# Use your existing docker-compose.yml
# Update environment variables for cloud
# Import database backup
# Import workflows
```

### 4. Update DNS and SSL
```bash
# Point domain to cloud instance
# Set up SSL certificates
# Test all workflows
```

## Cloud Deployment Templates

### Docker Compose for Cloud
```yaml
version: '3.8'

services:
  n8n:
    image: docker.n8n.io/n8nio/n8n:latest
    restart: unless-stopped
    ports:
      - "5678:5678"
    environment:
      # Cloud-optimized settings
      DB_TYPE: postgresdb
      DB_POSTGRESDB_HOST: ${DB_HOST}
      DB_POSTGRESDB_PORT: 5432
      DB_POSTGRESDB_DATABASE: ${DB_NAME}
      DB_POSTGRESDB_USER: ${DB_USER}
      DB_POSTGRESDB_PASSWORD: ${DB_PASSWORD}
      
      N8N_HOST: ${DOMAIN}
      N8N_PROTOCOL: https
      WEBHOOK_URL: https://${DOMAIN}
      
      # Performance settings
      EXECUTIONS_PROCESS: main
      EXECUTIONS_TIMEOUT: 300
      EXECUTIONS_TIMEOUT_MAX: 600
      
      # Security
      N8N_ENCRYPTION_KEY: ${ENCRYPTION_KEY}
      N8N_JWT_AUTH_HEADER: authorization
      
      # Logging
      N8N_LOG_LEVEL: info
      N8N_LOG_OUTPUT: console
      
    volumes:
      - n8n_data:/home/node/.n8n
    healthcheck:
      test: ["CMD-SHELL", "wget --no-verbose --tries=1 --spider http://localhost:5678/healthz || exit 1"]
      interval: 30s
      timeout: 10s
      retries: 3

volumes:
  n8n_data:
    driver: local
```

### Kubernetes Deployment
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: n8n-deployment
spec:
  replicas: 2
  selector:
    matchLabels:
      app: n8n
  template:
    metadata:
      labels:
        app: n8n
    spec:
      containers:
      - name: n8n
        image: docker.n8n.io/n8nio/n8n:latest
        ports:
        - containerPort: 5678
        env:
        - name: DB_TYPE
          value: "postgresdb"
        - name: DB_POSTGRESDB_HOST
          valueFrom:
            secretKeyRef:
              name: n8n-secrets
              key: db-host
        # ... other environment variables
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "2Gi"
            cpu: "1000m"
```

## Security Considerations for Cloud

### 1. Environment Variables
```bash
# Never put secrets in Dockerfiles
# Use cloud provider secret managers
# AWS Secrets Manager
# Azure Key Vault
# GCP Secret Manager
```

### 2. Network Security
```bash
# Use private subnets for databases
# Configure security groups/firewalls
# Enable VPC/VNet protection
# Use managed databases when possible
```

### 3. SSL/TLS
```bash
# Use Let's Encrypt or cloud SSL
# Enable HSTS headers
# Configure proper cipher suites
```

### 4. Monitoring
```bash
# Enable cloud monitoring
# Set up alerts for failures
# Monitor resource usage
# Track API rate limits
```

## Recommendations by Use Case

### Small Team/Startup (< $50/month budget)
1. **Railway** - Easiest setup, good value
2. **Hetzner VPS** - Best price/performance
3. **Render** - Good free tier

### Growing Business ($50-150/month budget)
1. **DigitalOcean** - Reliable, simple
2. **N8N Cloud Pro** - Managed, professional
3. **AWS/Azure** - Enterprise features

### Enterprise (> $150/month budget)
1. **AWS/Azure/GCP** - Full control, compliance
2. **N8N Cloud Enterprise** - Premium support
3. **Multi-cloud setup** - High availability

## Next Steps

1. **Choose your cloud provider** based on budget and requirements
2. **Set up a staging environment** first
3. **Test migration** with non-critical workflows
4. **Plan rollback strategy** in case of issues
5. **Monitor costs** and optimize as needed

Would you like me to help you deploy to a specific cloud provider or create deployment scripts for your preferred option?
