# N8N Infrastructure Setup Script for Windows
# This script sets up the complete N8N automation infrastructure with PostgreSQL and HTTPS

param(
    [string]$Domain = "localhost",
    [string]$AdminEmail = "admin@example.com",
    [switch]$GenerateCerts = $false,
    [switch]$StartServices = $false,
    [switch]$SetupCredentials = $false
)

Write-Host "=== N8N Automation Infrastructure Setup ===" -ForegroundColor Cyan
Write-Host "Setting up N8N with PostgreSQL database and HTTPS proxy" -ForegroundColor Green
Write-Host ""

# Step 1: Check prerequisites
Write-Host "1. Checking prerequisites..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version
    Write-Host "✓ Docker found: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker not found. Please install Docker Desktop." -ForegroundColor Red
    exit 1
}

try {
    $composeVersion = docker-compose --version
    Write-Host "✓ Docker Compose found: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker Compose not found. Please install Docker Compose." -ForegroundColor Red
    exit 1
}

# Step 2: Create .env file if it doesn't exist
Write-Host ""
Write-Host "2. Setting up environment variables..." -ForegroundColor Yellow
if (-not (Test-Path ".env")) {
    Write-Host "Creating .env file from template..." -ForegroundColor Cyan
    
    # Generate a random 32-character encryption key
    $encryptionKey = -join ((1..32) | ForEach-Object { [char]((65..90) + (97..122) + (48..57) | Get-Random) })
    
    # Generate a strong PostgreSQL password
    $postgresPassword = -join ((1..20) | ForEach-Object { [char]((65..90) + (97..122) + (48..57) + (33..47) | Get-Random) })
    
    $envContent = @"
# PostgreSQL Configuration
POSTGRES_PASSWORD=$postgresPassword

# N8N Configuration
N8N_HOST=$Domain
N8N_ENCRYPTION_KEY=$encryptionKey
ADMIN_EMAIL=$AdminEmail

# API Keys and Tokens (Fill these in after setup)
# OPENAI_API_KEY=sk-your-openai-key-here
# TWITTER_API_KEY=your-twitter-api-key-here
# TWITTER_API_SECRET=your-twitter-api-secret-here
# TWITTER_ACCESS_TOKEN=your-twitter-access-token-here
# TWITTER_ACCESS_TOKEN_SECRET=your-twitter-access-token-secret-here
# LINKEDIN_CLIENT_ID=your-linkedin-client-id-here
# LINKEDIN_CLIENT_SECRET=your-linkedin-client-secret-here
# META_APP_ID=your-meta-app-id-here
# META_APP_SECRET=your-meta-app-secret-here
# SLACK_WEBHOOK_URL=https://hooks.slack.com/services/your/webhook/url
"@
    
    $envContent | Out-File -FilePath ".env" -Encoding UTF8
    Write-Host "✓ .env file created with generated passwords" -ForegroundColor Green
    Write-Host "  Postgres Password: $postgresPassword" -ForegroundColor Magenta
    Write-Host "  N8N Encryption Key: $encryptionKey" -ForegroundColor Magenta
} else {
    Write-Host "✓ .env file already exists" -ForegroundColor Green
}

# Step 3: Generate SSL certificates if requested
Write-Host ""
Write-Host "3. SSL Certificate Setup..." -ForegroundColor Yellow
if ($GenerateCerts -or -not (Test-Path "nginx\ssl\nginx-selfsigned.crt")) {
    Write-Host "Generating self-signed SSL certificates..." -ForegroundColor Cyan
    try {
        & ".\generate-ssl-certs.ps1" -Domain $Domain
        Write-Host "✓ SSL certificates generated" -ForegroundColor Green
    } catch {
        Write-Host "Attempting to generate certificates using Docker..." -ForegroundColor Cyan
        docker run --rm -v "${pwd}\nginx\ssl:/certs" alpine/openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /certs/nginx-selfsigned.key -out /certs/nginx-selfsigned.crt -subj "/C=CA/ST=Ontario/L=Toronto/O=N8N Automation/CN=$Domain"
        Write-Host "✓ SSL certificates generated using Docker" -ForegroundColor Green
    }
} else {
    Write-Host "✓ SSL certificates already exist" -ForegroundColor Green
}

# Step 4: Create additional directories
Write-Host ""
Write-Host "4. Creating required directories..." -ForegroundColor Yellow
$directories = @("n8n_custom", "nginx\webroot")
foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "✓ Created directory: $dir" -ForegroundColor Green
    } else {
        Write-Host "✓ Directory already exists: $dir" -ForegroundColor Green
    }
}

# Step 5: Start services if requested
if ($StartServices) {
    Write-Host ""
    Write-Host "5. Starting N8N services..." -ForegroundColor Yellow
    Write-Host "Pulling latest images..." -ForegroundColor Cyan
    docker-compose pull
    
    Write-Host "Starting services..." -ForegroundColor Cyan
    docker-compose up -d
    
    Write-Host "Waiting for services to be ready..." -ForegroundColor Cyan
    Start-Sleep -Seconds 30
    
    # Check service status
    $services = @("n8n_postgres", "n8n_instance", "n8n_nginx")
    foreach ($service in $services) {
        $status = docker inspect --format='{{.State.Status}}' $service 2>$null
        if ($status -eq "running") {
            Write-Host "✓ $service is running" -ForegroundColor Green
        } else {
            Write-Host "✗ $service is not running (Status: $status)" -ForegroundColor Red
        }
    }
} else {
    Write-Host ""
    Write-Host "5. Services not started (use -StartServices flag to start)" -ForegroundColor Yellow
}

# Step 6: Display credentials setup instructions
if ($SetupCredentials) {
    Write-Host ""
    Write-Host "6. N8N Credentials Setup Instructions" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "After N8N is running, access the web interface at:" -ForegroundColor White
    Write-Host "  https://$Domain (or https://localhost if using default)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Set up the following credentials in N8N:" -ForegroundColor White
    Write-Host ""
    Write-Host "1. OpenAI API Credentials:" -ForegroundColor Magenta
    Write-Host "   - Name: 'OpenAI_API'" -ForegroundColor White
    Write-Host "   - Type: HTTP Request Auth > Header Auth" -ForegroundColor White
    Write-Host "   - Header: Authorization" -ForegroundColor White
    Write-Host "   - Value: Bearer YOUR_OPENAI_API_KEY" -ForegroundColor White
    Write-Host ""
    Write-Host "2. Twitter API v2 Credentials:" -ForegroundColor Magenta
    Write-Host "   - Name: 'Twitter_API'" -ForegroundColor White
    Write-Host "   - Type: Twitter API" -ForegroundColor White
    Write-Host "   - Fill in Consumer Key, Consumer Secret, Access Token, Access Token Secret" -ForegroundColor White
    Write-Host ""
    Write-Host "3. LinkedIn Marketing Credentials:" -ForegroundColor Magenta
    Write-Host "   - Name: 'LinkedIn_API'" -ForegroundColor White
    Write-Host "   - Type: OAuth2 API" -ForegroundColor White
    Write-Host "   - Fill in Client ID and Client Secret" -ForegroundColor White
    Write-Host ""
    Write-Host "4. Meta/Instagram Graph API:" -ForegroundColor Magenta
    Write-Host "   - Name: 'Meta_API'" -ForegroundColor White
    Write-Host "   - Type: OAuth2 API" -ForegroundColor White
    Write-Host "   - Fill in App ID and App Secret" -ForegroundColor White
    Write-Host ""
    Write-Host "5. Slack Webhook:" -ForegroundColor Magenta
    Write-Host "   - Name: 'Slack_Webhook'" -ForegroundColor White
    Write-Host "   - Type: HTTP Request Auth > Header Auth" -ForegroundColor White
    Write-Host "   - Or use the Slack node directly with webhook URL" -ForegroundColor White
    Write-Host ""
    Write-Host "6. PostgreSQL Database:" -ForegroundColor Magenta
    Write-Host "   - Name: 'Automation_DB'" -ForegroundColor White
    Write-Host "   - Type: Postgres" -ForegroundColor White
    Write-Host "   - Host: postgres" -ForegroundColor White
    Write-Host "   - Database: automation" -ForegroundColor White
    Write-Host "   - User: n8n_user" -ForegroundColor White
    Write-Host "   - Password: (from .env file)" -ForegroundColor White
    Write-Host "   - Port: 5432" -ForegroundColor White
}

Write-Host ""
Write-Host "=== Setup Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Edit the .env file with your actual API keys and domain" -ForegroundColor White
Write-Host "2. Run: .\setup-n8n.ps1 -StartServices to start the services" -ForegroundColor White
Write-Host "3. Run: .\setup-n8n.ps1 -SetupCredentials to see credential setup instructions" -ForegroundColor White
Write-Host "4. Access N8N at https://$Domain" -ForegroundColor White
Write-Host ""
Write-Host "For production deployment:" -ForegroundColor Yellow
Write-Host "- Replace self-signed certificates with Let's Encrypt certificates" -ForegroundColor White
Write-Host "- Update domain and email in .env file" -ForegroundColor White
Write-Host "- Secure the database with stronger passwords" -ForegroundColor White
Write-Host "- Configure firewall rules" -ForegroundColor White
