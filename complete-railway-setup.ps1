# Complete Railway Setup Script for TK Automations
# Run this script step by step after Railway login

param(
    [string]$ProjectName = "TK-Automations"
)

Write-Host "🚀 TK Automations Railway Setup" -ForegroundColor Cyan
Write-Host "===============================" -ForegroundColor Cyan
Write-Host ""

# Function to check Railway authentication
function Test-RailwayAuth {
    try {
        $result = railway whoami 2>$null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

# Step 1: Check if logged in
Write-Host "1. Checking Railway authentication..." -ForegroundColor Yellow

if (Test-RailwayAuth) {
    Write-Host "   ✓ Already logged into Railway" -ForegroundColor Green
} else {
    Write-Host "   ⚠ Not logged into Railway" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "   Please run this command first:" -ForegroundColor Cyan
    Write-Host "   railway login" -ForegroundColor White
    Write-Host ""
    Write-Host "   Then run this script again." -ForegroundColor Gray
    exit 1
}

# Step 2: Initialize project
Write-Host ""
Write-Host "2. Creating Railway project '$ProjectName'..." -ForegroundColor Yellow

try {
    railway init $ProjectName
    Write-Host "   ✓ Project '$ProjectName' created successfully" -ForegroundColor Green
} catch {
    Write-Host "   ⚠ Project creation failed, trying to link existing..." -ForegroundColor Yellow
    try {
        railway link
        Write-Host "   ✓ Linked to existing Railway project" -ForegroundColor Green
    } catch {
        Write-Host "   ✗ Failed to create or link project" -ForegroundColor Red
        Write-Host "     Error: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

# Step 3: Add PostgreSQL
Write-Host ""
Write-Host "3. Adding PostgreSQL database..." -ForegroundColor Yellow

try {
    railway add postgresql
    Write-Host "   ✓ PostgreSQL database added" -ForegroundColor Green
    Start-Sleep -Seconds 3
} catch {
    Write-Host "   ⚠ Database might already exist" -ForegroundColor Yellow
}

# Step 4: Set environment variables
Write-Host ""
Write-Host "4. Setting environment variables..." -ForegroundColor Yellow

$envVars = @{
    "N8N_ENCRYPTION_KEY" = "TkBrandSeqAuto2025N8nEncryptKey32Ch"
    "GENERIC_TIMEZONE" = "America/Toronto"
    "N8N_DIAGNOSTICS_ENABLED" = "false"
    "N8N_LOG_LEVEL" = "info"
    "N8N_LOG_OUTPUT" = "console"
    "DB_TYPE" = "postgresdb"
    "DB_POSTGRESDB_HOST" = "`${{Postgres.PGHOST}}"
    "DB_POSTGRESDB_PORT" = "`${{Postgres.PGPORT}}"
    "DB_POSTGRESDB_DATABASE" = "`${{Postgres.PGDATABASE}}"
    "DB_POSTGRESDB_USER" = "`${{Postgres.PGUSER}}"
    "DB_POSTGRESDB_PASSWORD" = "`${{Postgres.PGPASSWORD}}"
    "N8N_HOST" = "`${{RAILWAY_STATIC_URL}}"
    "N8N_PROTOCOL" = "https"
    "WEBHOOK_URL" = "https://`${{RAILWAY_STATIC_URL}}"
    "N8N_PORT" = "5678"
    "EXECUTIONS_TIMEOUT" = "300"
    "EXECUTIONS_TIMEOUT_MAX" = "600"
    "EXECUTIONS_PROCESS" = "main"
    "N8N_SECURE_COOKIE" = "true"
    "NODE_ENV" = "production"
}

foreach ($var in $envVars.GetEnumerator()) {
    try {
        Write-Host "   Setting $($var.Key)..." -ForegroundColor Gray
        railway variables set "$($var.Key)" "$($var.Value)"
    } catch {
        Write-Host "   ⚠ Failed to set $($var.Key)" -ForegroundColor Yellow
    }
}

Write-Host "   ✓ Environment variables configured" -ForegroundColor Green

# Step 5: Deploy
Write-Host ""
Write-Host "5. Deploying TK Automations to Railway..." -ForegroundColor Yellow
Write-Host "   This will take a few minutes to build and deploy..." -ForegroundColor Gray

try {
    railway up --detach
    Write-Host "   ✓ Deployment started successfully!" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Deployment failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 6: Show status
Write-Host ""
Write-Host "6. Checking deployment status..." -ForegroundColor Yellow

Start-Sleep -Seconds 10

try {
    Write-Host ""
    Write-Host "Railway Status:" -ForegroundColor Cyan
    railway status
    
    Write-Host ""
    Write-Host "Your Railway URL:" -ForegroundColor Cyan
    railway domain
    
} catch {
    Write-Host "   ⚠ Could not retrieve status immediately" -ForegroundColor Yellow
    Write-Host "   Run 'railway status' and 'railway domain' manually" -ForegroundColor Gray
}

# Final instructions
Write-Host ""
Write-Host "🎉 TK Automations Deployment Complete!" -ForegroundColor Green
Write-Host "=======================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. 🌐 Access your N8N instance:" -ForegroundColor White
Write-Host "   Run: railway domain" -ForegroundColor Gray
Write-Host "   Then open the URL in your browser" -ForegroundColor Gray
Write-Host ""
Write-Host "2. 🔑 Create N8N admin account:" -ForegroundColor White
Write-Host "   You'll be prompted when you first visit the URL" -ForegroundColor Gray
Write-Host ""
Write-Host "3. 📋 Import your workflows:" -ForegroundColor White
Write-Host "   Settings > Import/Export in N8N interface" -ForegroundColor Gray
Write-Host "   Upload these files:" -ForegroundColor Gray
Write-Host "   - tk-brand-content-sequence-generator.json" -ForegroundColor Gray
Write-Host "   - tk-brand-full-workflow.json" -ForegroundColor Gray
Write-Host "   - tk-content-validation-approval.json" -ForegroundColor Gray
Write-Host "   - tk-slack-approval-handler.json" -ForegroundColor Gray
Write-Host ""
Write-Host "4. ⚙️ Configure API credentials in N8N:" -ForegroundColor White
Write-Host "   - OpenAI API key" -ForegroundColor Gray
Write-Host "   - Social media API keys" -ForegroundColor Gray
Write-Host "   - Slack webhooks" -ForegroundColor Gray
Write-Host ""
Write-Host "5. 📊 Monitor your deployment:" -ForegroundColor White
Write-Host "   railway logs --follow" -ForegroundColor Gray
Write-Host "   railway status" -ForegroundColor Gray
Write-Host ""
Write-Host "💰 Expected monthly cost: $10-25" -ForegroundColor Cyan
Write-Host "🔗 Railway dashboard: https://railway.app/dashboard" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your TK Automations are now running 24/7 in the cloud! 🚀" -ForegroundColor Green
