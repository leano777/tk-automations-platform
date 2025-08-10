# Native N8N Installation Guide

## Converting from Docker to Native Installation

This guide will help you migrate from your current Docker setup to a native N8N installation on Windows.

## Prerequisites

### Required Software
1. **Node.js** (v18+ recommended)
2. **PostgreSQL** (v13+ recommended)
3. **Git** (for cloning repositories)
4. **PowerShell** (for scripts)

### Optional (for production)
5. **PM2** (process management)
6. **Nginx** (reverse proxy)

## Step 1: Install Dependencies

### Install Node.js
```powershell
# Using Chocolatey (recommended)
choco install nodejs

# Or download from: https://nodejs.org/
# Verify installation
node --version
npm --version
```

### Install PostgreSQL
```powershell
# Using Chocolatey
choco install postgresql --params '/Password:your_password'

# Or download from: https://www.postgresql.org/download/windows/
```

### Install PM2 (Process Manager)
```powershell
npm install -g pm2
pm2 --version
```

## Step 2: Database Setup

### Create Database and User
```sql
-- Connect to PostgreSQL as admin
psql -U postgres

-- Create database
CREATE DATABASE automation;

-- Create user (use your existing password from .env)
CREATE USER n8n_user WITH PASSWORD 'Tk4Brand3Seq#2025!AutoDb';

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE automation TO n8n_user;

-- Connect to the automation database
\c automation n8n_user

-- Run your existing database schema
-- (Copy content from init-db/01-create-tables.sql)
```

## Step 3: Install N8N

### Global Installation
```powershell
# Install N8N globally
npm install -g n8n

# Verify installation
n8n --version
```

### Local Installation (Alternative)
```powershell
# Create project directory
mkdir C:\n8n-native
cd C:\n8n-native

# Initialize npm project
npm init -y

# Install N8N locally
npm install n8n

# Create package.json scripts
```

## Step 4: Environment Configuration

### Create Environment File
Create `C:\n8n-native\.env`:
```env
# Database Configuration
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=localhost
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=automation
DB_POSTGRESDB_USER=n8n_user
DB_POSTGRESDB_PASSWORD=Tk4Brand3Seq#2025!AutoDb

# N8N Configuration
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http
WEBHOOK_URL=http://localhost:5678

# Security
N8N_ENCRYPTION_KEY=TkBrandSeqAuto2025N8nEncryptKey32Ch

# Paths
N8N_USER_FOLDER=C:\n8n-native\.n8n
N8N_LOG_LEVEL=info

# Timezone
GENERIC_TIMEZONE=America/Toronto

# Disable telemetry
N8N_DIAGNOSTICS_ENABLED=false
```

## Step 5: N8N Configuration

### Create Startup Script
Create `start-n8n.ps1`:
```powershell
# Load environment variables
Get-Content .env | ForEach-Object {
    if ($_ -match '^([^#][^=]+)=(.*)$') {
        [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'Process')
    }
}

# Start N8N
Write-Host "Starting N8N..." -ForegroundColor Green
n8n start
```

### Create PM2 Configuration
Create `ecosystem.config.js`:
```javascript
module.exports = {
  apps: [{
    name: 'n8n-tradekeep',
    script: 'n8n',
    args: 'start',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '1G',
    env: {
      NODE_ENV: 'production',
      DB_TYPE: 'postgresdb',
      DB_POSTGRESDB_HOST: 'localhost',
      DB_POSTGRESDB_PORT: '5432',
      DB_POSTGRESDB_DATABASE: 'automation',
      DB_POSTGRESDB_USER: 'n8n_user',
      DB_POSTGRESDB_PASSWORD: 'Tk4Brand3Seq#2025!AutoDb',
      N8N_HOST: 'localhost',
      N8N_PORT: '5678',
      N8N_PROTOCOL: 'http',
      N8N_ENCRYPTION_KEY: 'TkBrandSeqAuto2025N8nEncryptKey32Ch',
      N8N_USER_FOLDER: 'C:\\n8n-native\\.n8n',
      WEBHOOK_URL: 'http://localhost:5678',
      GENERIC_TIMEZONE: 'America/Toronto',
      N8N_DIAGNOSTICS_ENABLED: 'false'
    }
  }]
};
```

## Step 6: Start N8N

### Method 1: Direct Start (Development)
```powershell
cd C:\n8n-native
.\start-n8n.ps1
```

### Method 2: PM2 (Production)
```powershell
cd C:\n8n-native
pm2 start ecosystem.config.js
pm2 save
pm2 startup
```

## Step 7: Migration from Docker

### Export Workflows from Docker N8N
```powershell
# Access your Docker N8N instance
# Go to Settings > Import/Export
# Export all workflows as JSON files
```

### Import to Native N8N
```powershell
# Start native N8N
# Go to http://localhost:5678
# Import your exported workflows
# Reconfigure credentials (they won't transfer)
```

### Migrate Database Data (if needed)
```powershell
# Export data from Docker PostgreSQL
docker-compose exec postgres pg_dump -U n8n_user automation > docker_backup.sql

# Import to native PostgreSQL
psql -U n8n_user -d automation -f docker_backup.sql
```

## Step 8: HTTPS Setup (Optional)

### Using Nginx
1. Install Nginx: `choco install nginx`
2. Configure reverse proxy in `nginx.conf`:
```nginx
server {
    listen 80;
    server_name localhost;
    
    location / {
        proxy_pass http://localhost:5678;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### Using IIS (Windows)
1. Install IIS with Application Request Routing
2. Configure reverse proxy rules
3. Add SSL certificate if needed

## Management Commands

### PM2 Commands
```powershell
# Start N8N
pm2 start n8n-tradekeep

# Stop N8N
pm2 stop n8n-tradekeep

# Restart N8N
pm2 restart n8n-tradekeep

# View logs
pm2 logs n8n-tradekeep

# Monitor
pm2 monit

# Auto-start on boot
pm2 startup
pm2 save
```

### Service Management
```powershell
# Create Windows service (using PM2)
pm2-installer

# Or use NSSM (Non-Sucking Service Manager)
choco install nssm
nssm install N8N-TradKeep "C:\Program Files\nodejs\node.exe" "C:\Users\%USERNAME%\AppData\Roaming\npm\node_modules\n8n\bin\n8n" start
```

## Advantages of Native Installation

1. **Performance**: No containerization overhead
2. **Debugging**: Easier to debug and develop
3. **Integration**: Better Windows integration
4. **Resources**: Direct access to system resources
5. **Customization**: More flexibility for custom modules
6. **Backup**: Simpler backup and restore procedures

## Disadvantages

1. **System Dependencies**: Need to manage Node.js, PostgreSQL versions
2. **Isolation**: Less isolated than Docker
3. **Deployment**: More complex multi-environment deployments
4. **Updates**: Manual dependency management

## Migration Checklist

- [ ] Install Node.js and PostgreSQL
- [ ] Create automation database with existing schema
- [ ] Install N8N globally or locally
- [ ] Configure environment variables
- [ ] Set up PM2 for process management
- [ ] Export workflows from Docker N8N
- [ ] Import workflows to native N8N
- [ ] Reconfigure all credentials
- [ ] Test all workflows
- [ ] Set up monitoring and logging
- [ ] Configure auto-start on boot
- [ ] Set up backup procedures

## Next Steps

1. **Choose installation method** (global vs local)
2. **Set up database** with your existing schema
3. **Configure environment** variables
4. **Migrate workflows** from Docker instance
5. **Set up process management** with PM2
6. **Configure monitoring** and alerts
