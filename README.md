# N8N Brand Sequence Automation Infrastructure

This repository contains a complete infrastructure setup for deploying a self-hosted N8N instance with PostgreSQL database, HTTPS proxy, and comprehensive secret management for social media automation workflows.

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Nginx Proxy   │    │   N8N Instance   │    │  PostgreSQL DB  │
│   (HTTPS/SSL)   │────│  (Workflows)     │────│  (automation)   │
│   Port 80/443   │    │   Port 5678      │    │   Port 5432     │
└─────────────────┘    └──────────────────┘    └─────────────────┘
         │                       │                       │
         │                       │                       │
    ┌────▼────┐             ┌────▼────┐             ┌────▼────┐
    │ Let's   │             │ API     │             │ Automation │
    │ Encrypt │             │ Integra-│             │ Database   │
    │ Certs   │             │ tions   │             │ Tables     │
    └─────────┘             └─────────┘             └───────────┘
```

## 📋 Prerequisites

- **Docker Desktop** (latest version)
- **Docker Compose** (included with Docker Desktop)
- **PowerShell** (Windows)
- **OpenSSL** (optional, for manual certificate generation)

## 🚀 Quick Start

### 1. Clone and Setup

```powershell
# Navigate to your project directory
cd "C:\Path\To\Your\Project"

# Run the setup script
.\setup-n8n.ps1
```

### 2. Configure Environment

Edit the generated `.env` file with your actual values:

```env
# PostgreSQL Configuration
POSTGRES_PASSWORD=your_strong_postgres_password_here

# N8N Configuration
N8N_HOST=your-domain.com  # or localhost for local development
N8N_ENCRYPTION_KEY=your_32_character_encryption_key_here
ADMIN_EMAIL=admin@your-domain.com
```

### 3. Start Services

```powershell
.\setup-n8n.ps1 -StartServices
```

### 4. Access N8N

Open your browser and navigate to:
- **Local Development**: https://localhost
- **Production**: https://your-domain.com

## 📊 Database Schema

The PostgreSQL database includes the following tables:

### `requests`
Stores automation requests and their status.
```sql
- id (UUID, Primary Key)
- request_type (VARCHAR) - Type of automation request
- status (VARCHAR) - pending, processing, completed, failed, cancelled
- priority (INTEGER) - 1-10 scale
- requester_id, requester_email (VARCHAR)
- request_data (JSONB) - Flexible request parameters
- workflow_id, execution_id (VARCHAR) - N8N identifiers
- created_at, updated_at, completed_at (TIMESTAMP)
- error_message (TEXT)
- tags (VARCHAR[]) - Categorization tags
```

### `content`
Stores generated content and metadata.
```sql
- id (UUID, Primary Key)
- request_id (UUID, Foreign Key)
- content_type (VARCHAR) - blog_post, social_media, email, ad_copy
- title (VARCHAR), content_text (TEXT), content_html (TEXT)
- metadata (JSONB) - Keywords, tone, audience, etc.
- ai_model_used (VARCHAR) - gpt-4, gpt-3.5-turbo, claude
- prompt_used (TEXT)
- word_count, character_count (INTEGER)
- language (VARCHAR)
- version (INTEGER) - Content versioning
- parent_content_id (UUID) - For revisions
- is_final (BOOLEAN)
- quality_score (DECIMAL) - AI-assessed quality
```

### `approvals`
Tracks approval workflows.
```sql
- id (UUID, Primary Key)
- content_id, request_id (UUID, Foreign Keys)
- approver_id, approver_email (VARCHAR)
- approval_status (VARCHAR) - pending, approved, rejected, changes_requested
- approval_level (INTEGER) - Multi-level approvals
- comments (TEXT)
- approved_at, rejected_at, deadline (TIMESTAMP)
- approval_token (VARCHAR) - Email-based approvals
- notification_sent (BOOLEAN)
- reminder_count (INTEGER)
```

### `publishing_logs`
Tracks content publishing across platforms.
```sql
- id (UUID, Primary Key)
- content_id, request_id (UUID, Foreign Keys)
- platform (VARCHAR) - twitter, linkedin, facebook, instagram, etc.
- platform_post_id (VARCHAR) - Platform-specific ID
- platform_url (TEXT) - URL to published content
- publish_status (VARCHAR) - scheduled, published, failed, deleted
- scheduled_at, published_at, failed_at (TIMESTAMP)
- error_message (TEXT)
- platform_response (JSONB) - Full API response
- engagement_data (JSONB) - Likes, shares, comments
```

### `performance_metrics`
Stores performance data and analytics.
```sql
- id (UUID, Primary Key)
- content_id (UUID, Foreign Key)
- publishing_log_id (UUID, Foreign Key)
- metric_type (VARCHAR) - engagement, reach, conversion
- metric_name (VARCHAR) - likes, shares, views, clicks
- metric_value (DECIMAL)
- metric_unit (VARCHAR) - count, percentage, rate, currency
- measurement_date (TIMESTAMP)
- platform (VARCHAR)
- source (VARCHAR) - platform_api, google_analytics, manual_entry
- additional_data (JSONB)
```

## 🔐 Credentials Setup

After N8N is running, configure these credentials in the N8N web interface:

### 1. OpenAI API
- **Name**: `OpenAI_API`
- **Type**: HTTP Request Auth > Header Auth
- **Header**: Authorization
- **Value**: Bearer YOUR_OPENAI_API_KEY

### 2. Twitter API v2
- **Name**: `Twitter_API`
- **Type**: Twitter API
- **Consumer Key**: Your Twitter consumer key
- **Consumer Secret**: Your Twitter consumer secret
- **Access Token**: Your Twitter access token
- **Access Token Secret**: Your Twitter access token secret

### 3. LinkedIn Marketing API
- **Name**: `LinkedIn_API`
- **Type**: OAuth2 API
- **Client ID**: Your LinkedIn client ID
- **Client Secret**: Your LinkedIn client secret
- **Auth URL**: https://www.linkedin.com/oauth/v2/authorization
- **Access Token URL**: https://www.linkedin.com/oauth/v2/accessToken
- **Scope**: w_member_social,r_liteprofile,r_emailaddress

### 4. Meta/Instagram Graph API
- **Name**: `Meta_API`
- **Type**: OAuth2 API
- **App ID**: Your Meta app ID
- **App Secret**: Your Meta app secret

### 5. Slack Webhook
- **Name**: `Slack_Webhook`
- **Type**: Webhook URL or use Slack node directly
- **URL**: https://hooks.slack.com/services/YOUR/WEBHOOK/URL

### 6. PostgreSQL Database
- **Name**: `Automation_DB`
- **Type**: Postgres
- **Host**: postgres (container name)
- **Database**: automation
- **User**: n8n_user
- **Password**: (from .env file)
- **Port**: 5432

## 🔧 Management Commands

### Start Services
```powershell
.\setup-n8n.ps1 -StartServices
```

### Stop Services
```powershell
docker-compose down
```

### View Logs
```powershell
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f n8n
docker-compose logs -f postgres
docker-compose logs -f nginx
```

### Backup Database
```powershell
docker-compose exec postgres pg_dump -U n8n_user automation > backup.sql
```

### Restore Database
```powershell
docker-compose exec -T postgres psql -U n8n_user automation < backup.sql
```

## 🌐 HTTPS and SSL Configuration

### Development (Self-Signed Certificates)
The setup script automatically generates self-signed certificates for local development.

### Production (Let's Encrypt)
For production deployments:

1. Update your domain in `.env`:
   ```env
   N8N_HOST=your-actual-domain.com
   ADMIN_EMAIL=admin@your-actual-domain.com
   ```

2. Start Certbot to obtain certificates:
   ```powershell
   docker-compose run --rm certbot
   ```

3. Update nginx configuration to use Let's Encrypt certificates:
   ```nginx
   ssl_certificate /etc/nginx/ssl/live/your-domain/fullchain.pem;
   ssl_certificate_key /etc/nginx/ssl/live/your-domain/privkey.pem;
   ```

4. Set up certificate renewal:
   ```powershell
   # Add to Windows Task Scheduler
   docker-compose run --rm certbot renew
   docker-compose exec nginx nginx -s reload
   ```

## 🔒 Security Best Practices

1. **Strong Passwords**: Use strong, unique passwords for all services
2. **Regular Updates**: Keep Docker images updated
3. **Firewall Rules**: Configure firewall to only allow necessary ports
4. **SSL Certificates**: Use valid SSL certificates for production
5. **Network Isolation**: Use Docker networks to isolate services
6. **Backup Strategy**: Implement regular database backups
7. **Monitor Logs**: Set up log monitoring and alerting

## 🏃‍♂️ Performance Optimization

### Database Optimization
- Regular VACUUM and ANALYZE operations
- Monitor query performance with `pg_stat_statements`
- Proper indexing (already included in schema)

### N8N Optimization
- Configure execution timeout limits
- Use queue mode for high-volume workflows
- Monitor memory usage and adjust limits

### Nginx Optimization
- Enable gzip compression (already configured)
- Configure proper caching headers
- Rate limiting (already configured)

## 📈 Monitoring and Alerting

### Health Checks
```powershell
# Check service status
docker-compose ps

# Check N8N health
curl -k https://localhost/healthz

# Check database connection
docker-compose exec postgres psql -U n8n_user -d automation -c "SELECT 1"
```

### Log Analysis
- Monitor nginx access logs for traffic patterns
- Monitor N8N execution logs for workflow errors
- Monitor PostgreSQL logs for performance issues

## 🐛 Troubleshooting

### Common Issues

1. **Port Conflicts**
   - Ensure ports 80, 443, and 5432 are not in use
   - Modify docker-compose.yml port mappings if needed

2. **SSL Certificate Issues**
   - Regenerate certificates: `.\generate-ssl-certs.ps1 -Domain localhost`
   - Check certificate validity: `openssl x509 -in nginx\ssl\nginx-selfsigned.crt -text -noout`

3. **Database Connection Issues**
   - Verify PostgreSQL is running: `docker-compose ps postgres`
   - Check database logs: `docker-compose logs postgres`
   - Test connection: `docker-compose exec postgres psql -U n8n_user automation`

4. **N8N Not Accessible**
   - Check all services are running: `docker-compose ps`
   - Verify nginx configuration: `docker-compose exec nginx nginx -t`
   - Check N8N logs: `docker-compose logs n8n`

### Getting Help

1. Check the logs for specific error messages
2. Verify all environment variables in `.env`
3. Ensure Docker Desktop is running and updated
4. Check firewall and antivirus settings

## 📁 File Structure

```
/
├── docker-compose.yml          # Main orchestration file
├── .env                        # Environment variables
├── .env.example               # Environment template
├── setup-n8n.ps1             # Main setup script
├── generate-ssl-certs.ps1     # SSL certificate generator
├── README.md                  # This documentation
├── init-db/                   # Database initialization
│   └── 01-create-tables.sql   # Database schema
├── nginx/                     # Nginx configuration
│   ├── nginx.conf            # Main nginx config
│   ├── ssl/                  # SSL certificates
│   └── webroot/              # Let's Encrypt webroot
└── n8n_custom/               # Custom N8N files
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Check the troubleshooting section above
- Review N8N documentation: https://docs.n8n.io/
- Check Docker documentation: https://docs.docker.com/
