# TradKeep Brand Sequence Automation Platform

<div align="center">

![TradKeep Automation](https://img.shields.io/badge/TradKeep-Automation-blue)
![N8N](https://img.shields.io/badge/N8N-Workflows-green)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-blue)
![Docker](https://img.shields.io/badge/Docker-Containerized-lightblue)
![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)

**Comprehensive AI-driven content generation and social media automation platform for TradKeep brand**

[Quick Start](#-quick-start) • [Architecture](#-architecture-overview) • [Deployment](#-deployment-guide) • [Workflows](#-workflows) • [Monitoring](#-monitoring--analytics)

</div>

## 📋 Table of Contents
- [Overview](#-overview)
- [Architecture Overview](#-architecture-overview)
- [System Requirements](#-system-requirements)
- [Environment Variables](#-environment-variables)
- [Quick Start](#-quick-start)
- [Deployment Guide](#-deployment-guide)
- [Workflows](#-workflows)
- [Database Schema](#-database-schema)
- [API Integrations](#-api-integrations)
- [Monitoring & Analytics](#-monitoring--analytics)
- [Troubleshooting](#-troubleshooting)
- [Security](#-security)
- [Contributing](#-contributing)

## 🎯 Overview

The TradKeep Brand Sequence Automation Platform is a comprehensive system that automates content generation, validation, approval, and publishing across multiple social media platforms. Built with N8N, PostgreSQL, and integrated AI services, it maintains brand consistency while scaling content production.

### Key Features

✅ **AI-Powered Content Generation** - GPT-4 integrated content creation with brand-specific prompts  
✅ **Automated Brand Validation** - Real-time scoring against TradKeep brand pillars  
✅ **Multi-Platform Publishing** - Instagram, Twitter, LinkedIn automated distribution  
✅ **Approval Workflows** - Multi-level content approval with email notifications  
✅ **Performance Tracking** - Comprehensive analytics and engagement monitoring  
✅ **Error Handling & Monitoring** - Sentry integration with Slack alerts  
✅ **Continuous Improvement** - AI-driven weekly performance analysis  

## 🏗️ Architecture Overview

```mermaid
graph TB
    subgraph "External APIs"
        A1[OpenAI GPT-4]
        A2[Twitter API v2]
        A3[LinkedIn API]
        A4[Instagram Graph API]
        A5[Slack Webhooks]
    end
    
    subgraph "Infrastructure Layer"
        B1[Nginx Proxy<br/>HTTPS/SSL<br/>Port 80/443]
        B2[Let's Encrypt<br/>SSL Certs]
        B3[Docker Network<br/>automation-network]
    end
    
    subgraph "Application Layer"
        C1[N8N Instance<br/>Workflow Engine<br/>Port 5678]
        C2[PostgreSQL DB<br/>automation<br/>Port 5432]
    end
    
    subgraph "Core Workflows"
        D1[Content Generator<br/>Brand Voice AI]
        D2[Validation & Approval<br/>Quality Control]
        D3[Platform Publishing<br/>Multi-channel Distribution]
        D4[Performance Tracking<br/>Analytics Collection]
        D5[Continuous Improvement<br/>Weekly AI Analysis]
    end
    
    subgraph "Database Tables"
        E1[requests<br/>Automation Requests]
        E2[content<br/>Generated Content]
        E3[approvals<br/>Approval Workflow]
        E4[publishing_logs<br/>Platform Publishing]
        E5[performance_metrics<br/>Analytics Data]
        E6[logs<br/>Error & Execution Logs]
        E7[brand_insights<br/>AI Analysis Results]
    end
    
    subgraph "Monitoring & Alerts"
        F1[Sentry<br/>Error Tracking]
        F2[Slack Notifications<br/>Team Alerts]
        F3[Email Reports<br/>Weekly Insights]
    end

    %% External API Connections
    A1 --> C1
    A2 --> C1
    A3 --> C1
    A4 --> C1
    A5 --> C1
    
    %% Infrastructure Flow
    B1 --> C1
    B2 --> B1
    
    %% Application Layer
    C1 --> C2
    C1 --> D1
    C1 --> D2
    C1 --> D3
    C1 --> D4
    C1 --> D5
    
    %% Database Connections
    D1 --> E1
    D1 --> E2
    D2 --> E3
    D3 --> E4
    D4 --> E5
    D5 --> E7
    C1 --> E6
    
    %% Monitoring
    C1 --> F1
    C1 --> F2
    D5 --> F3
    
    classDef external fill:#e1f5fe
    classDef infrastructure fill:#f3e5f5
    classDef application fill:#e8f5e8
    classDef workflow fill:#fff3e0
    classDef database fill:#fce4ec
    classDef monitoring fill:#f1f8e9
    
    class A1,A2,A3,A4,A5 external
    class B1,B2,B3 infrastructure
    class C1,C2 application
    class D1,D2,D3,D4,D5 workflow
    class E1,E2,E3,E4,E5,E6,E7 database
    class F1,F2,F3 monitoring
```

### Architecture Components

| Component | Purpose | Technology | Port |
|-----------|---------|------------|------|
| **Nginx Proxy** | HTTPS termination, load balancing | Nginx | 80/443 |
| **N8N Workflow Engine** | Automation orchestration | N8N | 5678 |
| **PostgreSQL Database** | Data persistence, analytics | PostgreSQL 14 | 5432 |
| **Docker Network** | Service isolation | Docker Compose | Internal |

## 💻 System Requirements

### Minimum Requirements
- **OS**: Windows 10/11, macOS 10.15+, Ubuntu 18.04+
- **Memory**: 8GB RAM (16GB recommended)
- **Storage**: 20GB available space
- **Docker**: Docker Desktop 4.0+ with Docker Compose v2
- **Network**: Stable internet connection for API calls

### Recommended Production Setup
- **Memory**: 32GB RAM
- **Storage**: 100GB SSD
- **CPU**: 4+ cores
- **OS**: Ubuntu 20.04 LTS or CentOS 8+

## 🔧 Environment Variables

### Core Infrastructure Variables

| Variable | Description | Required | Example Value | Notes |
|----------|-------------|----------|---------------|-------|
| `POSTGRES_PASSWORD` | PostgreSQL database password | ✅ | `SecurePassword123!` | Use strong 16+ char password |
| `N8N_HOST` | Domain or hostname for N8N | ✅ | `localhost` or `your-domain.com` | Use localhost for dev |
| `N8N_ENCRYPTION_KEY` | N8N encryption key (32 chars) | ✅ | `TkBrandSeqAuto2025N8nEncryptKey32Ch` | Must be exactly 32 characters |
| `ADMIN_EMAIL` | Administrator email | ✅ | `admin@tradekeep.com` | Used for SSL cert generation |

### Error Handling & Monitoring

| Variable | Description | Required | Example Value | Notes |
|----------|-------------|----------|---------------|-------|
| `SENTRY_DSN` | Sentry error tracking DSN | 🔶 | `https://key@sentry.io/project-id` | Get from Sentry dashboard |
| `SLACK_ERROR_CHANNEL` | Slack channel for error alerts | 🔶 | `#automation-alerts` | Include the # symbol |
| `SLACK_BOT_TOKEN` | Slack bot token for API access | 🔶 | `xoxb-your-slack-bot-token` | From Slack app settings |
| `ENABLE_ERROR_TRACKING` | Enable Sentry error tracking | ❌ | `true` | Default: true |
| `ENABLE_SLACK_ALERTS` | Enable Slack error notifications | ❌ | `true` | Default: true |
| `ENABLE_EMAIL_ALERTS` | Enable email error notifications | ❌ | `false` | Default: false |
| `DEFAULT_MAX_RETRIES` | Default retry count for failures | ❌ | `3` | Default: 3 |
| `DEFAULT_RETRY_DELAY` | Default retry delay (ms) | ❌ | `5000` | Default: 5000ms |

### Performance & Monitoring

| Variable | Description | Required | Example Value | Notes |
|----------|-------------|----------|---------------|-------|
| `ENABLE_PERFORMANCE_MONITORING` | Enable performance tracking | ❌ | `true` | Default: true |
| `LOG_RETENTION_DAYS` | How long to keep logs | ❌ | `30` | Default: 30 days |
| `METRICS_COLLECTION_INTERVAL` | Metrics collection frequency (seconds) | ❌ | `300` | Default: 5 minutes |

### API Keys (Stored in N8N Credentials)

| API Service | Required | Purpose | Where to Configure |
|-------------|----------|---------|--------------------|
| **OpenAI API** | ✅ | Content generation with GPT-4 | N8N Credentials: `OpenAI_API` |
| **Twitter API v2** | 🔶 | Tweet publishing and engagement | N8N Credentials: `Twitter_API` |
| **LinkedIn API** | 🔶 | Professional content publishing | N8N Credentials: `LinkedIn_API` |
| **Instagram Graph API** | 🔶 | Instagram post automation | N8N Credentials: `Meta_API` |
| **Slack Webhook** | 🔶 | Team notifications | N8N Credentials: `Slack_Webhook` |

### Environment File Example

```bash
# Copy .env.example to .env and update these values

# ===== CORE INFRASTRUCTURE =====
POSTGRES_PASSWORD=YourStrongPasswordHere123!
N8N_HOST=localhost  # Use your domain for production
N8N_ENCRYPTION_KEY=TkBrandSeq2025AutomationKey32Char  # Exactly 32 characters
ADMIN_EMAIL=admin@tradekeep.com

# ===== ERROR HANDLING & MONITORING =====
SENTRY_DSN=https://your-sentry-dsn@sentry.io/project-id
SLACK_ERROR_CHANNEL=#automation-alerts
SLACK_BOT_TOKEN=xoxb-your-slack-bot-token
ENABLE_ERROR_TRACKING=true
ENABLE_SLACK_ALERTS=true
ENABLE_EMAIL_ALERTS=false
DEFAULT_MAX_RETRIES=3
DEFAULT_RETRY_DELAY=5000

# ===== PERFORMANCE & MONITORING =====
ENABLE_PERFORMANCE_MONITORING=true
LOG_RETENTION_DAYS=30
METRICS_COLLECTION_INTERVAL=300
```

### Security Notes

🔐 **Never commit API keys to version control**  
🔑 **Use environment variables for all secrets**  
🛡️ **Rotate credentials regularly**  
📝 **Document credential rotation procedures**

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

## 🚢 Deployment Guide

### Development Deployment

#### 1. Prerequisites Check
```powershell
# Verify Docker is running
docker version
docker-compose version

# Check available ports
netstat -ano | findstr ":80 :443 :5432"
```

#### 2. Environment Setup
```powershell
# Clone or navigate to project directory
cd "C:\Path\To\TK-Automation"

# Copy environment template
cp .env.example .env

# Edit .env with your values (minimum required):
# POSTGRES_PASSWORD=YourSecurePassword123!
# N8N_HOST=localhost
# N8N_ENCRYPTION_KEY=TkBrandSeq2025AutomationKey32Char
# ADMIN_EMAIL=admin@tradekeep.com
```

#### 3. Infrastructure Startup
```powershell
# Generate SSL certificates for local development
.\generate-ssl-certs.ps1 -Domain localhost

# Start all services
docker-compose up -d

# Verify services are running
docker-compose ps
```

#### 4. Initial Configuration
1. **Access N8N**: Navigate to https://localhost
2. **Accept SSL warning** (self-signed certificate)
3. **Create admin account** when prompted
4. **Import workflows** from `/workflows/production/`
5. **Configure credentials** (see [Credentials Setup](#-credentials-setup))

### Production Deployment

#### 1. Server Preparation
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Configure firewall
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

#### 2. Domain & DNS Configuration
- **Point your domain** to server IP address
- **Update .env** with production domain:
  ```env
  N8N_HOST=automation.tradekeep.com
  ADMIN_EMAIL=admin@tradekeep.com
  ```

#### 3. SSL Certificate Setup
```bash
# Start services without SSL first
docker-compose up -d

# Generate Let's Encrypt certificates
docker-compose run --rm certbot certonly --webroot \
  --webroot-path=/var/www/certbot \
  --email admin@tradekeep.com \
  --agree-tos --no-eff-email \
  -d automation.tradekeep.com

# Update nginx config for SSL
# (Edit nginx/nginx.conf to use Let's Encrypt certs)

# Restart nginx with SSL
docker-compose restart nginx
```

#### 4. Production Monitoring Setup
```bash
# Set up log rotation
sudo nano /etc/logrotate.d/docker-compose

# Configure automated backups
crontab -e
# Add: 0 2 * * * docker-compose exec postgres pg_dump -U n8n_user automation > /backup/automation_$(date +\%Y\%m\%d).sql

# Set up certificate renewal
# Add: 0 3 * * 0 docker-compose run --rm certbot renew && docker-compose restart nginx
```

### Scaling & High Availability

#### Load Balancer Setup
```nginx
upstream n8n_backend {
    server n8n1:5678;
    server n8n2:5678;
    server n8n3:5678;
}
```

#### Database Clustering
- **Primary-Replica Setup**: For read scaling
- **Connection Pooling**: PgBouncer integration
- **Backup Strategy**: Automated daily backups with retention

## 🔄 Workflows

### Core Workflow Architecture

```mermaid
flowchart TD
    A[Content Request] --> B[Workflow 1: Content Generator]
    B --> C{Brand Validation}
    C -->|Pass| D[Workflow 2: Validation & Approval]
    C -->|Fail| E[Regeneration Loop]
    E --> B
    D --> F{Approval Status}
    F -->|Approved| G[Workflow 3: Platform Publishing]
    F -->|Rejected| H[Revision Process]
    H --> B
    G --> I[Workflow 4: Performance Tracking]
    I --> J[Workflow 5: Continuous Improvement]
    J --> K[Weekly Analysis Reports]
```

### Workflow Details

| # | Workflow Name | Purpose | Trigger | Duration | Dependencies |
|---|---------------|---------|---------|----------|--------------|
| **1** | [Content Generator](workflows/production/tk-brand-content-generator-v2.json) | AI-powered brand content creation | Webhook/Manual | 30-60s | OpenAI API |
| **2** | [Validation & Approval](workflows/production/tk-content-validation-approval.json) | Quality control and approval workflow | Auto from WF1 | 5-10s | SMTP/Slack |
| **3** | [Platform Publishing](workflows/production/tk-formatting-scheduling.json) | Multi-platform content distribution | Auto from WF2 | 15-30s | Social APIs |
| **4** | [Performance Tracking](workflows/production/tk-performance-tracking.json) | Analytics and engagement monitoring | Scheduled (Daily) | 5-15 min | Platform APIs |
| **5** | [Continuous Improvement](workflows/production/tk-continuous-improvement-loop.json) | AI-driven performance analysis | Scheduled (Weekly) | 10-15 min | OpenAI API |

### Workflow 1: Content Generator

**Purpose**: Generate brand-consistent content using AI with TradKeep brand pillars

**Key Features**:
- 🧠 **Brand Pillar Mapping**: Automatically maps topics to TK brand pillars
- 🎨 **Voice Consistency**: Maintains tough-love coaching tone
- 🔄 **Revision Support**: Handles feedback and regeneration
- 🎥 **Multi-Format**: Supports various content types

**Input Schema**:
```json
{
  "topic": "Psychology over strategy in trading",
  "contentType": "deep-educational",
  "platform": "instagram",
  "urgency": "normal",
  "revision_context": {
    "is_revision": false,
    "feedback": [],
    "revised_by": null
  }
}
```

### Workflow 2: Validation & Approval

**Purpose**: Automated brand validation with human approval workflow

**Validation Criteria**:
- **Voice Consistency** (1-10): Tough love coaching tone
- **Psychology Focus** (1-10): Mental game over technical analysis
- **Contrarian Approach** (1-10): Challenges common beliefs
- **Systems Language** (1-10): Internal operating system focus

**Approval Flow**:
1. **Auto-Approval**: Score ≥8 → Direct to publishing
2. **Manual Review**: Score 6-7 → Email approval request
3. **Regeneration**: Score <6 → Back to content generation

### Workflow 3: Platform Publishing

**Purpose**: Format and distribute content across social platforms

**Supported Platforms**:
- 📷 **Instagram**: Carousel posts with branded slides
- 🐦 **Twitter**: Threaded posts with optimal length
- 💼 **LinkedIn**: Professional formatting with hashtags
- 📱 **Future**: TikTok, YouTube Shorts, Facebook

**Scheduling Features**:
- **Optimal Timing**: Platform-specific best posting times
- **Queue Management**: Prevents content overlap
- **Error Handling**: Retry logic for API failures

### Workflow 4: Performance Tracking

**Purpose**: Collect and analyze engagement metrics across platforms

**Metrics Collected**:
- **Engagement**: Likes, comments, shares, saves
- **Reach**: Impressions, profile visits, follower growth
- **Conversion**: Link clicks, website visits, lead generation

**Data Sources**:
- Platform APIs (real-time)
- Google Analytics (website traffic)
- Manual entry (offline metrics)

### Workflow 5: Continuous Improvement

**Purpose**: Weekly AI analysis to identify successful content patterns

**Analysis Features**:
- **Top/Bottom 10%**: Percentile-based performance analysis
- **Language Patterns**: Successful vs unsuccessful messaging
- **Content Themes**: High-performing topic identification
- **Platform Insights**: Channel-specific recommendations

**Report Delivery**:
- 📧 **Email Reports**: HTML formatted with metrics
- 📊 **Slack Updates**: Real-time team notifications
- 📄 **JSON Export**: Raw data for further analysis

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
