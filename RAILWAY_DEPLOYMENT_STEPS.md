# 🚀 Railway Deployment - Step by Step Guide

Follow these exact steps to deploy your TradKeep N8N automation to Railway.

## Prerequisites Check ✅

You have:
- [x] Node.js v20.17.0
- [x] npm v10.8.2  
- [x] Railway CLI v4.6.1
- [x] All deployment files created

## Step 1: Railway Authentication 🔐

Open your terminal and run:
```powershell
railway login
```

This will:
1. Open your browser to https://railway.app
2. If you don't have an account, sign up with GitHub
3. Complete the authentication process
4. Return to your terminal when complete

## Step 2: Create Railway Project 📁

```powershell
railway init --name "tradekeep-n8n-automation"
```

Select:
- **Template**: Choose "Empty Project" (we have our own Dockerfile)
- **Confirm project name**: tradekeep-n8n-automation

## Step 3: Add PostgreSQL Database 🗃️

```powershell
railway add postgresql
```

This creates a managed PostgreSQL database for your N8N instance.

## Step 4: Configure Environment Variables ⚙️

Run each of these commands (copy-paste one by one):

```powershell
# Core N8N Configuration
railway variables set N8N_ENCRYPTION_KEY="TkBrandSeqAuto2025N8nEncryptKey32Ch"
railway variables set GENERIC_TIMEZONE="America/Toronto"
railway variables set N8N_DIAGNOSTICS_ENABLED="false"
railway variables set N8N_LOG_LEVEL="info"
railway variables set N8N_LOG_OUTPUT="console"

# Database Configuration (Railway PostgreSQL references)
railway variables set DB_TYPE="postgresdb"
railway variables set DB_POSTGRESDB_HOST='${{Postgres.PGHOST}}'
railway variables set DB_POSTGRESDB_PORT='${{Postgres.PGPORT}}'
railway variables set DB_POSTGRESDB_DATABASE='${{Postgres.PGDATABASE}}'
railway variables set DB_POSTGRESDB_USER='${{Postgres.PGUSER}}'
railway variables set DB_POSTGRESDB_PASSWORD='${{Postgres.PGPASSWORD}}'

# N8N URL Configuration (Railway references)  
railway variables set N8N_HOST='${{RAILWAY_STATIC_URL}}'
railway variables set N8N_PROTOCOL="https"
railway variables set WEBHOOK_URL='https://${{RAILWAY_STATIC_URL}}'
railway variables set N8N_PORT="5678"

# Performance Settings
railway variables set EXECUTIONS_TIMEOUT="300"
railway variables set EXECUTIONS_TIMEOUT_MAX="600" 
railway variables set EXECUTIONS_PROCESS="main"

# Security
railway variables set N8N_SECURE_COOKIE="true"
railway variables set NODE_ENV="production"
```

## Step 5: Deploy Your Application 🚀

```powershell
railway up --detach
```

This will:
1. Build your Docker image from `Dockerfile.railway`
2. Deploy to Railway's infrastructure
3. Start your N8N instance with PostgreSQL

## Step 6: Monitor Deployment 📊

Check deployment status:
```powershell
railway status
```

View logs:
```powershell
railway logs --follow
```

Get your N8N URL:
```powershell
railway domain
```

## Step 7: Access Your N8N Instance 🌐

1. **Get your Railway URL**: Copy the URL from `railway domain` command
2. **Open in browser**: Visit your Railway URL (will be like `https://your-app-name.up.railway.app`)
3. **Create admin account**: N8N will prompt you to create the first admin account
4. **Accept any SSL warnings**: Railway provides automatic HTTPS

## Step 8: Import Your Workflows 📋

1. **In N8N interface**: Go to **Settings** > **Import/Export**
2. **Import workflows**: Upload these JSON files one by one:
   - `tk-brand-content-sequence-generator.json`
   - `tk-brand-full-workflow.json` 
   - `tk-content-validation-approval.json`
   - `tk-slack-approval-handler.json`

## Step 9: Configure API Credentials 🔑

You'll need to reconfigure these in N8N Credentials:

### OpenAI API
- **Name**: `OpenAI_API`
- **Type**: HTTP Request Auth > Header Auth
- **Header**: Authorization
- **Value**: Bearer YOUR_OPENAI_API_KEY

### Social Media APIs
Configure as needed:
- **Twitter API v2**
- **LinkedIn Marketing API** 
- **Meta/Instagram Graph API**
- **Slack Webhook**

### PostgreSQL Database (Auto-configured)
- **Name**: `Automation_DB`
- **Type**: Postgres
- **Host**: Will be auto-filled by Railway
- **Database**: Will be auto-filled by Railway
- **User**: Will be auto-filled by Railway
- **Password**: Will be auto-filled by Railway

## Step 10: Test Your Workflows 🧪

1. **Test each workflow individually**
2. **Check database connections**
3. **Verify API integrations**
4. **Run sample automations**

## Useful Railway Commands 🛠️

```powershell
# View all environment variables
railway vars

# Connect to database
railway connect postgres

# View real-time logs
railway logs --follow

# Check service status
railway status

# Add custom domain (optional)
railway domain add your-domain.com
```

## Troubleshooting 🆘

### If deployment fails:
```powershell
railway logs
```
Check for build errors and fix Dockerfile issues.

### If N8N doesn't start:
```powershell
railway logs --follow
```
Look for database connection or environment variable issues.

### If workflows don't work:
1. Check API credentials in N8N
2. Verify environment variables: `railway vars`
3. Test database connection

## Expected Costs 💰

- **Hobby plan**: ~$5-10/month for light usage
- **Production usage**: ~$15-25/month for your automation volume
- **Database**: Included in Railway PostgreSQL service
- **Traffic**: Generous free allowance

Monitor costs at: https://railway.app/dashboard

## What Happens Next? ✨

Once deployed:
1. **Your N8N instance** runs 24/7 on Railway
2. **Automatic HTTPS** - no SSL certificate management
3. **Managed database** - backups and maintenance handled
4. **Auto-scaling** - handles varying workloads
5. **Easy updates** - deploy with `railway up`

## Success Indicators ✅

You'll know it's working when:
- [ ] Railway deployment shows "Active"
- [ ] N8N interface loads at your Railway URL
- [ ] Can create admin account
- [ ] Workflows import successfully
- [ ] Database queries work in N8N
- [ ] API credentials validate
- [ ] Test workflows execute

## Next Steps After Success 🎯

1. **Point your domain** to Railway (optional)
2. **Set up monitoring** alerts
3. **Schedule regular backups**
4. **Optimize workflow performance**
5. **Monitor Railway usage and costs**

---

## Need Help? 🆘

If you encounter issues:
1. Check Railway dashboard for errors
2. Review N8N logs: `railway logs`
3. Test each component individually
4. Verify environment variables
5. Check API rate limits and quotas

Good luck with your deployment! 🚀
