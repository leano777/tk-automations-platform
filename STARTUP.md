# 🚀 Quick Startup Guide

## Prerequisites Check
- [ ] Docker Desktop is installed and running
- [ ] PowerShell is available
- [ ] Port 80, 443, 5432 are available (not in use by other applications)

## Step 1: Generate SSL Certificates

**Option A: Using Docker (Recommended)**
```powershell
docker run --rm -v "${pwd}\nginx\ssl:/certs" alpine/openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /certs/nginx-selfsigned.key -out /certs/nginx-selfsigned.crt -subj "/C=CA/ST=Ontario/L=Toronto/O=TK Automation/CN=localhost"
```

**Option B: Using OpenSSL (if installed)**
```powershell
.\generate-ssl-certs.ps1 -Domain localhost
```

## Step 2: Start the Infrastructure

```powershell
# Pull the latest images
docker-compose pull

# Start all services in background
docker-compose up -d

# Check service status
docker-compose ps
```

## Step 3: Verify Services

Wait 30-60 seconds for services to initialize, then:

```powershell
# Check if all services are running
docker-compose ps

# Check logs if there are issues
docker-compose logs n8n
docker-compose logs postgres
docker-compose logs nginx
```

## Step 4: Access N8N

1. **Open browser**: Navigate to https://localhost
2. **Accept SSL warning** (expected with self-signed certificate)
3. **Complete N8N setup**:
   - Create admin account
   - Set up basic preferences
   - Skip telemetry if desired

## Step 5: Configure Credentials

Follow the detailed guide in `n8n-credentials-setup.md` to configure:
- OpenAI API
- Twitter API v2
- LinkedIn Marketing API
- Meta/Instagram Graph API
- Slack Webhook
- PostgreSQL Database

## Step 6: Test Database Connection

Once N8N is running, test the database connection:

```powershell
# Connect to database container
docker-compose exec postgres psql -U n8n_user -d automation

# Run a test query
SELECT * FROM requests LIMIT 5;

# Exit database
\q
```

## Common Issues & Solutions

### Issue: "Docker daemon not running"
**Solution**: Start Docker Desktop and wait for it to fully initialize

### Issue: "Port already in use"
**Solution**: 
```powershell
# Check what's using the ports
netstat -ano | findstr :80
netstat -ano | findstr :443
netstat -ano | findstr :5432

# Stop conflicting services or modify docker-compose.yml port mappings
```

### Issue: "SSL Certificate Error" 
**Solution**: This is expected with self-signed certificates. Click "Advanced" → "Proceed to localhost (unsafe)"

### Issue: "N8N not accessible"
**Solution**:
```powershell
# Check service logs
docker-compose logs nginx
docker-compose logs n8n

# Restart services
docker-compose restart nginx n8n
```

### Issue: "Database connection failed"
**Solution**:
```powershell
# Check PostgreSQL logs
docker-compose logs postgres

# Restart database
docker-compose restart postgres

# Wait for health check to pass
docker-compose ps postgres
```

## Management Commands

```powershell
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Restart specific service
docker-compose restart n8n

# View logs (all services)
docker-compose logs -f

# View logs (specific service)
docker-compose logs -f n8n

# Update images and restart
docker-compose pull
docker-compose down
docker-compose up -d

# Backup database
docker-compose exec postgres pg_dump -U n8n_user automation > backup.sql

# Access database shell
docker-compose exec postgres psql -U n8n_user automation
```

## Production Deployment Notes

For production deployment:

1. **Update .env file** with your actual domain and email
2. **Replace self-signed certificates** with Let's Encrypt certificates
3. **Configure firewall** to allow only necessary traffic
4. **Set up monitoring** and log aggregation
5. **Implement backup strategy** for both database and N8N workflows
6. **Use strong passwords** and rotate them regularly
7. **Configure SMTP** for N8N email notifications

## File Structure Overview

```
├── docker-compose.yml          # Main orchestration
├── .env                        # Environment variables
├── nginx/
│   ├── nginx.conf             # Nginx configuration
│   └── ssl/                   # SSL certificates
├── init-db/
│   └── 01-create-tables.sql   # Database schema
├── n8n_custom/                # Custom N8N files
├── README.md                  # Full documentation
├── STARTUP.md                 # This guide
└── n8n-credentials-setup.md   # Credential setup guide
```

## Success Indicators

✅ **All services show "running" status** in `docker-compose ps`
✅ **N8N accessible** at https://localhost (SSL warning is expected)
✅ **Database tables created** (check logs for "successfully applied")
✅ **Nginx proxy working** (N8N loads through HTTPS)

---

**Need Help?** 
- Check the detailed README.md for comprehensive documentation
- Review logs using `docker-compose logs [service-name]`
- Ensure Docker Desktop is running and up to date
