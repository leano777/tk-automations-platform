# TradKeep N8N Railway Deployment Script
# This script automates the deployment of your N8N automation platform to Railway

param(
    [switch]$SkipInstall,
    [switch]$SetupOnly,
    [string]$ProjectName = "tradekeep-n8n-automation"
)

Write-Host "🚀 TradKeep N8N Railway Deployment" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Function to check if command exists
function Test-Command {
    param($Command)
    $null = Get-Command $Command -ErrorAction SilentlyContinue
    return $?
}

# Check prerequisites
Write-Host "1. Checking prerequisites..." -ForegroundColor Yellow

# Check Node.js
if (Test-Command "node") {
    $nodeVersion = node --version
    Write-Host "   ✓ Node.js: $nodeVersion" -ForegroundColor Green
} else {
    Write-Host "   ✗ Node.js not found. Please install Node.js first." -ForegroundColor Red
    exit 1
}

# Check npm
if (Test-Command "npm") {
    $npmVersion = npm --version
    Write-Host "   ✓ npm: v$npmVersion" -ForegroundColor Green
} else {
    Write-Host "   ✗ npm not found. Please install npm first." -ForegroundColor Red
    exit 1
}

# Install Railway CLI
if (-not $SkipInstall) {
    Write-Host ""
    Write-Host "2. Installing Railway CLI..." -ForegroundColor Yellow
    
    try {
        if (Test-Command "railway") {
            $railwayVersion = railway --version
            Write-Host "   ✓ Railway CLI already installed: $railwayVersion" -ForegroundColor Green
        } else {
            Write-Host "   Installing Railway CLI globally..." -ForegroundColor Gray
            npm install -g @railway/cli
            Write-Host "   ✓ Railway CLI installed successfully" -ForegroundColor Green
        }
    } catch {
        Write-Host "   ✗ Failed to install Railway CLI: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "     Try running as administrator or install manually: npm install -g @railway/cli" -ForegroundColor Yellow
        exit 1
    }
}

# Login to Railway
Write-Host ""
Write-Host "3. Railway Authentication..." -ForegroundColor Yellow
Write-Host "   Please complete the login process in your browser..." -ForegroundColor Gray

try {
    railway login
    Write-Host "   ✓ Railway login successful" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Railway login failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "     Please try again or visit https://railway.app to sign up" -ForegroundColor Yellow
    exit 1
}

if ($SetupOnly) {
    Write-Host ""
    Write-Host "✅ Setup completed! Railway CLI is ready." -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Run this script again without -SetupOnly to deploy" -ForegroundColor White
    Write-Host "2. Or manually run: railway init" -ForegroundColor White
    exit 0
}

# Initialize Railway project
Write-Host ""
Write-Host "4. Creating Railway project..." -ForegroundColor Yellow

try {
    Write-Host "   Creating project '$ProjectName'..." -ForegroundColor Gray
    railway init --name $ProjectName
    Write-Host "   ✓ Railway project created successfully" -ForegroundColor Green
} catch {
    Write-Host "   ⚠ Project creation failed, trying to link existing..." -ForegroundColor Yellow
    try {
        railway link
        Write-Host "   ✓ Linked to existing Railway project" -ForegroundColor Green
    } catch {
        Write-Host "   ✗ Failed to create or link Railway project: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

# Add PostgreSQL database
Write-Host ""
Write-Host "5. Adding PostgreSQL database..." -ForegroundColor Yellow

try {
    railway add --database postgresql
    Write-Host "   ✓ PostgreSQL database added successfully" -ForegroundColor Green
    Start-Sleep -Seconds 3  # Wait for database to initialize
} catch {
    Write-Host "   ⚠ Database add failed, it might already exist" -ForegroundColor Yellow
}

# Set environment variables
Write-Host ""
Write-Host "6. Configuring environment variables..." -ForegroundColor Yellow

$envVars = @{
    # Core N8N Configuration
    "N8N_ENCRYPTION_KEY" = "TkBrandSeqAuto2025N8nEncryptKey32Ch"
    "GENERIC_TIMEZONE" = "America/Toronto"
    "N8N_DIAGNOSTICS_ENABLED" = "false"
    "N8N_LOG_LEVEL" = "info"
    "N8N_LOG_OUTPUT" = "console"
    
    # Database Configuration (Railway PostgreSQL references)
    "DB_TYPE" = "postgresdb"
    "DB_POSTGRESDB_HOST" = "`${{Postgres.PGHOST}}"
    "DB_POSTGRESDB_PORT" = "`${{Postgres.PGPORT}}"
    "DB_POSTGRESDB_DATABASE" = "`${{Postgres.PGDATABASE}}"
    "DB_POSTGRESDB_USER" = "`${{Postgres.PGUSER}}"
    "DB_POSTGRESDB_PASSWORD" = "`${{Postgres.PGPASSWORD}}"
    
    # N8N URL Configuration (Railway references)
    "N8N_HOST" = "`${{RAILWAY_STATIC_URL}}"
    "N8N_PROTOCOL" = "https"
    "WEBHOOK_URL" = "https://`${{RAILWAY_STATIC_URL}}"
    "N8N_PORT" = "5678"
    
    # Performance Settings
    "EXECUTIONS_TIMEOUT" = "300"
    "EXECUTIONS_TIMEOUT_MAX" = "600"
    "EXECUTIONS_PROCESS" = "main"
    
    # Security Headers
    "N8N_SECURE_COOKIE" = "true"
    "NODE_ENV" = "production"
}

foreach ($var in $envVars.GetEnumerator()) {
    try {
        Write-Host "   Setting $($var.Key)..." -ForegroundColor Gray
        railway variables set "$($var.Key)=$($var.Value)"
    } catch {
        Write-Host "   ⚠ Failed to set $($var.Key): $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host "   ✓ Environment variables configured" -ForegroundColor Green

# Create database schema
Write-Host ""
Write-Host "7. Database schema setup..." -ForegroundColor Yellow
Write-Host "   The database schema will be created automatically on first N8N startup" -ForegroundColor Gray
Write-Host "   Your existing schema from init-db/01-create-tables.sql will be preserved" -ForegroundColor Gray

# Deploy the application
Write-Host ""
Write-Host "8. Deploying to Railway..." -ForegroundColor Yellow
Write-Host "   This may take a few minutes..." -ForegroundColor Gray

try {
    railway up --detach
    Write-Host "   ✓ Deployment initiated successfully" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Deployment failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "     Check your Dockerfile.railway and railway.json files" -ForegroundColor Yellow
    exit 1
}

# Get deployment information
Write-Host ""
Write-Host "9. Getting deployment information..." -ForegroundColor Yellow

try {
    Start-Sleep -Seconds 5  # Wait for deployment to start
    $status = railway status 2>$null
    Write-Host "   ✓ Deployment status retrieved" -ForegroundColor Green
} catch {
    Write-Host "   ⚠ Could not retrieve status immediately" -ForegroundColor Yellow
}

# Final instructions
Write-Host ""
Write-Host "🎉 Deployment Complete!" -ForegroundColor Green
Write-Host "======================" -ForegroundColor Green
Write-Host ""
Write-Host "Your TradKeep N8N automation platform is deploying to Railway!" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. 📊 Check deployment status:" -ForegroundColor White
Write-Host "   railway status" -ForegroundColor Gray
Write-Host ""
Write-Host "2. 📝 View deployment logs:" -ForegroundColor White
Write-Host "   railway logs --follow" -ForegroundColor Gray
Write-Host ""
Write-Host "3. 🌐 Get your N8N URL:" -ForegroundColor White
Write-Host "   railway domain" -ForegroundColor Gray
Write-Host ""
Write-Host "4. 🔑 Setup N8N admin account:" -ForegroundColor White
Write-Host "   - Open your Railway URL in browser" -ForegroundColor Gray
Write-Host "   - Create admin account when prompted" -ForegroundColor Gray
Write-Host "   - Import your existing workflows" -ForegroundColor Gray
Write-Host ""
Write-Host "5. ⚙️  Configure API credentials:" -ForegroundColor White
Write-Host "   - OpenAI API key for content generation" -ForegroundColor Gray
Write-Host "   - Social media API keys (Twitter, LinkedIn, etc.)" -ForegroundColor Gray
Write-Host "   - Slack webhook for notifications" -ForegroundColor Gray
Write-Host ""
Write-Host "6. 📋 Import workflows:" -ForegroundColor White
Write-Host "   - Use Settings > Import/Export in N8N" -ForegroundColor Gray
Write-Host "   - Import from your JSON workflow files" -ForegroundColor Gray
Write-Host ""
Write-Host "🔗 Useful Railway commands:" -ForegroundColor Cyan
Write-Host "   railway logs           - View application logs" -ForegroundColor Gray
Write-Host "   railway vars           - View environment variables" -ForegroundColor Gray
Write-Host "   railway domain         - Manage custom domains" -ForegroundColor Gray
Write-Host "   railway connect postgres - Connect to database" -ForegroundColor Gray
Write-Host ""
Write-Host "💰 Cost monitoring:" -ForegroundColor Cyan
Write-Host "   Expected monthly cost: `$10-25 for your automation volume" -ForegroundColor Gray
Write-Host "   Monitor usage at: https://railway.app/dashboard" -ForegroundColor Gray
Write-Host ""
Write-Host "🆘 Need help? Check the Railway dashboard or run:" -ForegroundColor Cyan
Write-Host "   railway help" -ForegroundColor Gray
