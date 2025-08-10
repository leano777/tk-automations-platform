# TradKeep N8N Migration Backup Script
# This script backs up your current Docker N8N data before migrating to Railway

param(
    [string]$BackupPath = ".\migration-backup",
    [switch]$SkipWorkflows,
    [switch]$SkipDatabase
)

Write-Host "💾 TradKeep N8N Migration Backup" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Create backup directory
if (-not (Test-Path $BackupPath)) {
    New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null
    Write-Host "✓ Created backup directory: $BackupPath" -ForegroundColor Green
}

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupDir = Join-Path $BackupPath "backup_$timestamp"
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

Write-Host "📁 Backup location: $backupDir" -ForegroundColor Yellow
Write-Host ""

# Check if Docker is running
Write-Host "1. Checking Docker status..." -ForegroundColor Yellow
try {
    $dockerStatus = docker info 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✓ Docker is running" -ForegroundColor Green
    } else {
        Write-Host "   ✗ Docker is not running" -ForegroundColor Red
        Write-Host "     Please start Docker Desktop first" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "   ✗ Docker not found or not running" -ForegroundColor Red
    exit 1
}

# Check if containers are running
Write-Host ""
Write-Host "2. Checking N8N containers..." -ForegroundColor Yellow
try {
    $containers = docker-compose ps --format json 2>$null | ConvertFrom-Json
    if ($containers) {
        Write-Host "   ✓ Found N8N containers:" -ForegroundColor Green
        foreach ($container in $containers) {
            $status = if ($container.State -eq "running") { "✓" } else { "⚠" }
            Write-Host "     $status $($container.Name): $($container.State)" -ForegroundColor Gray
        }
    } else {
        Write-Host "   ⚠ No containers found - checking if they exist..." -ForegroundColor Yellow
        $allContainers = docker-compose ps -a --format json 2>$null | ConvertFrom-Json
        if ($allContainers) {
            Write-Host "   Found stopped containers. Starting them..." -ForegroundColor Yellow
            docker-compose up -d
            Start-Sleep -Seconds 10
        } else {
            Write-Host "   ✗ No N8N containers found. Make sure you're in the right directory." -ForegroundColor Red
            exit 1
        }
    }
} catch {
    Write-Host "   ⚠ Could not check container status" -ForegroundColor Yellow
}

# Backup database
if (-not $SkipDatabase) {
    Write-Host ""
    Write-Host "3. Backing up PostgreSQL database..." -ForegroundColor Yellow
    
    $dbBackupFile = Join-Path $backupDir "database_backup.sql"
    
    try {
        Write-Host "   Exporting database to $dbBackupFile..." -ForegroundColor Gray
        docker-compose exec -T postgres pg_dump -U n8n_user automation > $dbBackupFile
        
        if (Test-Path $dbBackupFile -and (Get-Item $dbBackupFile).Length -gt 0) {
            $fileSize = [math]::Round((Get-Item $dbBackupFile).Length / 1KB, 2)
            Write-Host "   ✓ Database backup created: ${fileSize}KB" -ForegroundColor Green
        } else {
            Write-Host "   ⚠ Database backup seems empty or failed" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "   ✗ Database backup failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "     Try: docker-compose exec postgres pg_dump -U n8n_user automation > database_backup.sql" -ForegroundColor Yellow
    }
}

# Backup N8N data volume
Write-Host ""
Write-Host "4. Backing up N8N data volume..." -ForegroundColor Yellow

$n8nBackupFile = Join-Path $backupDir "n8n_data_backup.tar"

try {
    Write-Host "   Creating N8N data backup..." -ForegroundColor Gray
    docker run --rm -v n8n-workflows_n8n_data:/data -v "${backupDir}:/backup" alpine tar czf /backup/n8n_data_backup.tar -C /data .
    
    if (Test-Path $n8nBackupFile) {
        $fileSize = [math]::Round((Get-Item $n8nBackupFile).Length / 1KB, 2)
        Write-Host "   ✓ N8N data backup created: ${fileSize}KB" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ N8N data backup failed or not found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ⚠ N8N data backup failed: $($_.Exception.Message)" -ForegroundColor Yellow
}

# Backup workflow files (if they exist as JSON files)
if (-not $SkipWorkflows) {
    Write-Host ""
    Write-Host "5. Backing up workflow files..." -ForegroundColor Yellow
    
    $workflowFiles = Get-ChildItem -Path . -Filter "*.json" -Exclude "package.json", "railway.json"
    if ($workflowFiles) {
        $workflowBackupDir = Join-Path $backupDir "workflows"
        New-Item -ItemType Directory -Path $workflowBackupDir -Force | Out-Null
        
        foreach ($file in $workflowFiles) {
            Copy-Item $file.FullName -Destination $workflowBackupDir
            Write-Host "   ✓ Copied: $($file.Name)" -ForegroundColor Gray
        }
        Write-Host "   ✓ Workflow files backed up" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ No workflow JSON files found in current directory" -ForegroundColor Yellow
        Write-Host "     You'll need to export them manually from N8N interface" -ForegroundColor Gray
    }
}

# Backup environment and configuration files
Write-Host ""
Write-Host "6. Backing up configuration files..." -ForegroundColor Yellow

$configFiles = @(".env", ".env.example", "docker-compose.yml")
foreach ($file in $configFiles) {
    if (Test-Path $file) {
        Copy-Item $file -Destination $backupDir
        Write-Host "   ✓ Copied: $file" -ForegroundColor Gray
    }
}

# Create a migration guide
$migrationGuide = @"
# Migration Guide - $timestamp

## Backup Contents

This backup contains:
- database_backup.sql: Complete PostgreSQL database dump
- n8n_data_backup.tar: N8N user data and settings
- workflows/: Exported workflow JSON files
- Configuration files (.env, docker-compose.yml)

## Restoration to Railway

1. **Database**: The PostgreSQL data will be automatically migrated when you connect to Railway's PostgreSQL
2. **Workflows**: Import JSON files through N8N Settings > Import/Export
3. **Credentials**: Reconfigure API keys in Railway N8N (credentials don't export for security)

## Commands for Restoration

### Restore Database to Railway:
```powershell
# Get Railway database URL
railway connect postgres
# Then in PostgreSQL prompt:
\i database_backup.sql
```

### Import Workflows:
1. Open Railway N8N URL in browser
2. Go to Settings > Import/Export  
3. Import each JSON file from workflows/ folder

## Important Notes

- API credentials must be reconfigured manually
- Test all workflows after import
- Update webhook URLs to use Railway domain
- Monitor Railway usage and costs

## Support

If you need help:
1. Check Railway logs: railway logs
2. Review N8N documentation
3. Test workflows in small batches
"@

$migrationGuide | Out-File -FilePath (Join-Path $backupDir "MIGRATION_GUIDE.md") -Encoding UTF8
Write-Host "   ✓ Created migration guide" -ForegroundColor Green

# Create a restoration script
$restorationScript = @'
# Railway Migration Restoration Script

Write-Host "🔄 TradKeep N8N Railway Migration Restoration" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "This script helps restore your backup to Railway N8N" -ForegroundColor Yellow
Write-Host ""

Write-Host "Manual steps required:" -ForegroundColor Cyan
Write-Host "1. Complete Railway deployment first" -ForegroundColor White
Write-Host "2. Access your Railway N8N URL" -ForegroundColor White
Write-Host "3. Create admin account" -ForegroundColor White
Write-Host "4. Import workflows via Settings > Import/Export" -ForegroundColor White
Write-Host "5. Reconfigure all API credentials" -ForegroundColor White
Write-Host "6. Test each workflow" -ForegroundColor White
Write-Host ""

Write-Host "Database restoration (if needed):" -ForegroundColor Cyan
Write-Host "railway connect postgres" -ForegroundColor Gray
Write-Host "# In PostgreSQL prompt:" -ForegroundColor Gray
Write-Host "\i database_backup.sql" -ForegroundColor Gray
Write-Host ""

Write-Host "Workflow files to import:" -ForegroundColor Cyan
Get-ChildItem -Path ".\workflows\*.json" | ForEach-Object {
    Write-Host "  - $($_.Name)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "✨ After restoration, remember to:" -ForegroundColor Yellow
Write-Host "   - Update webhook URLs" -ForegroundColor White  
Write-Host "   - Test all automations" -ForegroundColor White
Write-Host "   - Monitor Railway usage" -ForegroundColor White
'@

$restorationScript | Out-File -FilePath (Join-Path $backupDir "restore-to-railway.ps1") -Encoding UTF8
Write-Host "   ✓ Created restoration script" -ForegroundColor Green

# Summary
Write-Host ""
Write-Host "🎉 Backup Complete!" -ForegroundColor Green
Write-Host "==================" -ForegroundColor Green
Write-Host ""
Write-Host "Backup location: $backupDir" -ForegroundColor Cyan
Write-Host ""
Write-Host "Contents:" -ForegroundColor Yellow
Get-ChildItem $backupDir -Recurse | ForEach-Object {
    $size = if ($_.PSIsContainer) { "folder" } else { "$([math]::Round($_.Length / 1KB, 1))KB" }
    Write-Host "  📁 $($_.Name) ($size)" -ForegroundColor Gray
}
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. 🚀 Deploy to Railway: .\deploy-to-railway.ps1" -ForegroundColor White
Write-Host "2. 📋 Import workflows using Railway N8N interface" -ForegroundColor White
Write-Host "3. ⚙️  Reconfigure API credentials" -ForegroundColor White
Write-Host "4. 🧪 Test all automations" -ForegroundColor White
Write-Host ""
Write-Host "💡 Keep this backup safe until migration is complete!" -ForegroundColor Yellow
