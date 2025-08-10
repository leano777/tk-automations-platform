# Deploy N8N to Railway - Quick Setup

Railway is perfect for your TradKeep automation platform because:
- ✅ **Automatic HTTPS** - No SSL certificate management
- ✅ **Built-in PostgreSQL** - Managed database included
- ✅ **Git-based deployment** - Push to deploy
- ✅ **Environment variables** - Easy configuration
- ✅ **Fair pricing** - Pay for what you use (~$10-25/month)

## 1. Prepare Your Repository

Create a new repository for Railway deployment:

```bash
# Create a new directory for Railway deployment
mkdir n8n-railway-deploy
cd n8n-railway-deploy

# Initialize git repository
git init
```

### Create Dockerfile
```dockerfile
FROM docker.n8n.io/n8nio/n8n:latest

# Set working directory
WORKDIR /data

# Copy any custom configurations (if needed)
# COPY custom-nodes ./custom-nodes

# Expose port
EXPOSE 5678

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s \
  CMD wget --quiet --tries=1 --spider http://localhost:5678/healthz || exit 1

# Start N8N
CMD ["n8n", "start"]
```

### Create railway.json (Optional Configuration)
```json
{
  "build": {
    "builder": "DOCKERFILE"
  },
  "deploy": {
    "healthcheckPath": "/healthz",
    "healthcheckTimeout": 30,
    "restartPolicyType": "ON_FAILURE",
    "restartPolicyMaxRetries": 10
  }
}
```

### Create .gitignore
```gitignore
.env
.n8n/
node_modules/
*.log
.DS_Store
```

## 2. Deploy to Railway

### Option A: Railway CLI (Recommended)
```bash
# Install Railway CLI
npm install -g @railway/cli

# Login to Railway
railway login

# Create new project
railway init

# Add PostgreSQL database
railway add postgresql

# Set environment variables
railway variables set N8N_ENCRYPTION_KEY="TkBrandSeqAuto2025N8nEncryptKey32Ch"
railway variables set GENERIC_TIMEZONE="America/Toronto"
railway variables set N8N_DIAGNOSTICS_ENABLED="false"

# Deploy
railway up
```

### Option B: GitHub Integration
1. **Push to GitHub**:
   ```bash
   git add .
   git commit -m "Initial N8N Railway deployment"
   git push origin main
   ```

2. **Connect on Railway Dashboard**:
   - Go to [railway.app](https://railway.app)
   - Sign up/login with GitHub
   - Create new project
   - Connect your GitHub repository
   - Add PostgreSQL database

## 3. Environment Variables

Set these in Railway dashboard or via CLI:

### Required Variables
```bash
# Database (Auto-configured by Railway PostgreSQL)
DATABASE_URL=postgresql://... (automatically set)
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=${{Postgres.PGHOST}}
DB_POSTGRESDB_PORT=${{Postgres.PGPORT}}
DB_POSTGRESDB_DATABASE=${{Postgres.PGDATABASE}}
DB_POSTGRESDB_USER=${{Postgres.PGUSER}}
DB_POSTGRESDB_PASSWORD=${{Postgres.PGPASSWORD}}

# N8N Configuration
N8N_HOST=${{RAILWAY_STATIC_URL}}
N8N_PROTOCOL=https
WEBHOOK_URL=https://${{RAILWAY_STATIC_URL}}
N8N_PORT=5678

# Security
N8N_ENCRYPTION_KEY=TkBrandSeqAuto2025N8nEncryptKey32Ch

# Settings
GENERIC_TIMEZONE=America/Toronto
N8N_DIAGNOSTICS_ENABLED=false
N8N_LOG_LEVEL=info
```

### Optional Variables (for your specific workflows)
```bash
# API Keys (set these after N8N is running)
OPENAI_API_KEY=your_openai_key_here
TWITTER_API_KEY=your_twitter_key_here
LINKEDIN_API_KEY=your_linkedin_key_here

# Slack Integration
SLACK_BOT_TOKEN=your_slack_bot_token
SLACK_ERROR_CHANNEL=#automation-alerts

# Performance
EXECUTIONS_TIMEOUT=300
EXECUTIONS_TIMEOUT_MAX=600
```

## 4. Database Migration

If you have existing data, migrate it:

```bash
# Export from your current Docker setup
docker-compose exec postgres pg_dump -U n8n_user automation > backup.sql

# Import to Railway PostgreSQL
# Get Railway database credentials from dashboard
psql $DATABASE_URL < backup.sql
```

## 5. Custom Domain (Optional)

### Add Your Domain
```bash
# Via CLI
railway domain add your-automation.tradekeep.com

# Or via Railway dashboard:
# Settings > Domains > Add Custom Domain
```

### DNS Configuration
```bash
# Add CNAME record:
# Type: CNAME
# Name: automation (or subdomain)
# Value: your-app-name.up.railway.app
```

## 6. Workflow Migration

### Export from Current N8N
1. Access your current N8N instance
2. Go to **Settings** > **Import/Export**
3. Export all workflows as JSON files

### Import to Railway N8N
1. Access your new Railway N8N URL
2. Create admin account
3. Go to **Settings** > **Import/Export**
4. Import your workflow JSON files
5. Reconfigure credentials (they don't transfer)

## 7. Complete Setup Script

Create `setup-railway.sh`:

```bash
#!/bin/bash
set -e

echo "🚀 Setting up N8N on Railway"

# Check if Railway CLI is installed
if ! command -v railway &> /dev/null; then
    echo "Installing Railway CLI..."
    npm install -g @railway/cli
fi

# Login to Railway
echo "Please login to Railway..."
railway login

# Initialize project
echo "Creating Railway project..."
railway init

# Add PostgreSQL
echo "Adding PostgreSQL database..."
railway add postgresql

# Set environment variables
echo "Setting environment variables..."
railway variables set N8N_ENCRYPTION_KEY="TkBrandSeqAuto2025N8nEncryptKey32Ch"
railway variables set GENERIC_TIMEZONE="America/Toronto"
railway variables set N8N_DIAGNOSTICS_ENABLED="false"
railway variables set N8N_LOG_LEVEL="info"
railway variables set EXECUTIONS_TIMEOUT="300"
railway variables set EXECUTIONS_TIMEOUT_MAX="600"

# Database configuration (using Railway's PostgreSQL service references)
railway variables set DB_TYPE="postgresdb"
railway variables set DB_POSTGRESDB_HOST='${{Postgres.PGHOST}}'
railway variables set DB_POSTGRESDB_PORT='${{Postgres.PGPORT}}'
railway variables set DB_POSTGRESDB_DATABASE='${{Postgres.PGDATABASE}}'
railway variables set DB_POSTGRESDB_USER='${{Postgres.PGUSER}}'
railway variables set DB_POSTGRESDB_PASSWORD='${{Postgres.PGPASSWORD}}'

# N8N configuration
railway variables set N8N_HOST='${{RAILWAY_STATIC_URL}}'
railway variables set N8N_PROTOCOL="https"
railway variables set WEBHOOK_URL='https://${{RAILWAY_STATIC_URL}}'
railway variables set N8N_PORT="5678"

echo "Environment variables set successfully!"
echo ""
echo "Next steps:"
echo "1. git add . && git commit -m 'Deploy to Railway' && git push"
echo "2. railway up"
echo "3. Configure your API credentials in N8N dashboard"
echo "4. Import your workflows"
echo ""
echo "Your N8N instance will be available at the URL shown after deployment."
```

## 8. Cost Estimation

### Railway Pricing (Pay-per-use)
- **Hobby Plan**: $5/month base + usage
- **Pro Plan**: $20/month base + usage

### Typical Monthly Costs
- **Small automation** (< 1000 executions/month): $5-10
- **Medium automation** (5000-10000 executions/month): $15-25
- **Heavy automation** (25000+ executions/month): $25-50

### Cost Comparison
| Provider | Setup Time | Monthly Cost | Management |
|----------|------------|--------------|------------|
| Railway | 10 minutes | $10-25 | Minimal |
| Docker Local | 30 minutes | $0 | High |
| AWS EC2 | 60 minutes | $40+ | Medium |
| N8N Cloud | 5 minutes | $50+ | None |

## 9. Monitoring and Maintenance

### Railway Dashboard Features
- **Real-time logs** - View application logs
- **Metrics** - CPU, memory, network usage
- **Deployments** - Track deployment history
- **Environment** - Manage variables easily

### Health Monitoring
```bash
# Check deployment status
railway status

# View logs
railway logs

# Connect to database
railway connect postgresql
```

### Backup Strategy
```bash
# Automated backup script
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
railway run pg_dump $DATABASE_URL > backup_$DATE.sql
```

## 10. Advantages of Railway for Your Use Case

✅ **Perfect for TradKeep workflows**:
- Automatic scaling for varying workloads
- Built-in database (no separate DB management)
- HTTPS by default (secure API integrations)
- Easy environment variable management
- Git-based deployments (version control)

✅ **Cost-effective**:
- No upfront infrastructure costs
- Pay only for actual usage
- No over-provisioning

✅ **Developer-friendly**:
- Deploy in minutes, not hours
- No Docker knowledge required
- Automatic builds from Git

## Next Steps

1. **Run the setup script** above
2. **Deploy your application** with `railway up`
3. **Access your N8N instance** at the provided URL
4. **Import your workflows** from your current setup
5. **Configure API credentials** in N8N dashboard
6. **Test all automations** to ensure they work correctly

Would you like me to help you with any specific part of the Railway deployment process?
