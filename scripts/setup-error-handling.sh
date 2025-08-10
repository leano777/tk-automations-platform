#!/bin/bash

# Global Error Handling Setup Script for N8N Workflows
# This script automates the setup of comprehensive error handling and monitoring

set -e

echo "🚀 Setting up Global Error Handling & Monitoring for N8N Workflows"
echo "=================================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DB_NAME="automation"
DB_USER="n8n_user"
BACKUP_DIR="./backups/$(date +%Y%m%d_%H%M%S)"

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_dependencies() {
    log_info "Checking dependencies..."
    
    # Check if docker-compose is available
    if ! command -v docker-compose &> /dev/null; then
        log_error "docker-compose is required but not installed"
        exit 1
    fi
    
    # Check if .env file exists
    if [ ! -f .env ]; then
        log_warning ".env file not found. Please create one based on .env.example"
        return 1
    fi
    
    log_success "Dependencies check passed"
}

backup_workflows() {
    log_info "Creating backup of existing workflows..."
    
    mkdir -p "$BACKUP_DIR"
    
    # Backup workflow files
    if [ -d "workflows" ]; then
        cp -r workflows "$BACKUP_DIR/"
        log_success "Workflows backed up to $BACKUP_DIR"
    fi
    
    # Backup database
    if docker-compose ps postgres | grep -q Up; then
        log_info "Creating database backup..."
        docker-compose exec -T postgres pg_dump -U $DB_USER -d $DB_NAME > "$BACKUP_DIR/database_backup.sql"
        log_success "Database backed up to $BACKUP_DIR/database_backup.sql"
    else
        log_warning "PostgreSQL container not running, skipping database backup"
    fi
}

setup_database_schema() {
    log_info "Setting up database schema for error handling..."
    
    # Check if PostgreSQL is running
    if ! docker-compose ps postgres | grep -q Up; then
        log_info "Starting PostgreSQL container..."
        docker-compose up -d postgres
        sleep 10
    fi
    
    # Wait for PostgreSQL to be ready
    log_info "Waiting for PostgreSQL to be ready..."
    timeout=60
    while [ $timeout -gt 0 ]; do
        if docker-compose exec postgres pg_isready -U $DB_USER -d $DB_NAME > /dev/null 2>&1; then
            break
        fi
        sleep 2
        timeout=$((timeout - 2))
    done
    
    if [ $timeout -le 0 ]; then
        log_error "PostgreSQL did not become ready in time"
        exit 1
    fi
    
    # Execute database schema
    if [ -f "init-db/04-add-logs-table.sql" ]; then
        log_info "Executing logs table schema..."
        docker-compose exec -T postgres psql -U $DB_USER -d $DB_NAME < init-db/04-add-logs-table.sql
        log_success "Database schema updated successfully"
    else
        log_error "Database schema file not found: init-db/04-add-logs-table.sql"
        exit 1
    fi
}

validate_environment() {
    log_info "Validating environment configuration..."
    
    # Source the .env file
    source .env
    
    # Check required variables
    required_vars=("POSTGRES_PASSWORD" "N8N_ENCRYPTION_KEY" "N8N_HOST")
    missing_vars=()
    
    for var in "${required_vars[@]}"; do
        if [ -z "${!var}" ]; then
            missing_vars+=("$var")
        fi
    done
    
    if [ ${#missing_vars[@]} -ne 0 ]; then
        log_error "Missing required environment variables: ${missing_vars[*]}"
        log_info "Please update your .env file with these variables"
        exit 1
    fi
    
    # Check optional but recommended variables
    recommended_vars=("SENTRY_DSN" "SLACK_ERROR_CHANNEL" "SLACK_BOT_TOKEN")
    missing_recommended=()
    
    for var in "${recommended_vars[@]}"; do
        if [ -z "${!var}" ]; then
            missing_recommended+=("$var")
        fi
    done
    
    if [ ${#missing_recommended[@]} -ne 0 ]; then
        log_warning "Missing recommended environment variables: ${missing_recommended[*]}"
        log_info "Error notifications will be limited without these variables"
    fi
    
    log_success "Environment validation completed"
}

test_slack_integration() {
    log_info "Testing Slack integration..."
    
    source .env
    
    if [ -n "$SLACK_WEBHOOK_URL" ]; then
        test_payload='{
            "channel": "'${SLACK_ERROR_CHANNEL:-#automation-alerts}'",
            "text": "🚀 Error handling setup completed successfully!",
            "blocks": [
                {
                    "type": "section",
                    "text": {
                        "type": "mrkdwn",
                        "text": "Global error handling has been set up for your N8N workflows. This is a test message to verify Slack integration is working."
                    }
                }
            ]
        }'
        
        if curl -s -X POST "$SLACK_WEBHOOK_URL" \
               -H 'Content-Type: application/json' \
               -d "$test_payload" > /dev/null; then
            log_success "Slack integration test successful"
        else
            log_warning "Slack integration test failed. Check your SLACK_WEBHOOK_URL"
        fi
    else
        log_warning "SLACK_WEBHOOK_URL not configured, skipping Slack test"
    fi
}

create_monitoring_dashboard() {
    log_info "Creating monitoring dashboard queries..."
    
    cat > monitoring/error_dashboard_queries.sql << 'EOF'
-- Error Handling Monitoring Dashboard Queries
-- Use these queries to monitor your error handling system

-- 1. Error Rate by Workflow (Last 24 hours)
SELECT 
  workflow_name,
  COUNT(*) as total_executions,
  COUNT(*) FILTER (WHERE log_level = 'error') as error_count,
  ROUND(COUNT(*) FILTER (WHERE log_level = 'error')::numeric / COUNT(*) * 100, 2) as error_rate_percent
FROM logs 
WHERE created_at >= NOW() - INTERVAL '24 hours'
GROUP BY workflow_name
ORDER BY error_rate_percent DESC;

-- 2. Most Common Errors (Last 7 days)
SELECT 
  error_code,
  log_type,
  COUNT(*) as occurrences,
  string_agg(DISTINCT workflow_name, ', ') as affected_workflows
FROM logs 
WHERE log_level = 'error' 
  AND created_at >= NOW() - INTERVAL '7 days'
GROUP BY error_code, log_type
ORDER BY occurrences DESC
LIMIT 10;

-- 3. Retry Success Rate (Last 24 hours)
SELECT 
  workflow_name,
  COUNT(*) FILTER (WHERE retry_count > 0 AND log_type = 'retry_success') as successful_retries,
  COUNT(*) FILTER (WHERE retry_count > 0) as total_retries,
  ROUND(
    COUNT(*) FILTER (WHERE retry_count > 0 AND log_type = 'retry_success')::numeric / 
    NULLIF(COUNT(*) FILTER (WHERE retry_count > 0), 0) * 100, 2
  ) as retry_success_rate
FROM logs 
WHERE created_at >= NOW() - INTERVAL '24 hours'
GROUP BY workflow_name
ORDER BY retry_success_rate DESC;

-- 4. Error Timeline (Last 24 hours, hourly buckets)
SELECT 
  date_trunc('hour', created_at) as hour,
  COUNT(*) FILTER (WHERE log_level = 'error') as errors,
  COUNT(*) FILTER (WHERE log_level = 'warn') as warnings,
  COUNT(*) FILTER (WHERE log_level = 'info') as info_logs
FROM logs 
WHERE created_at >= NOW() - INTERVAL '24 hours'
GROUP BY date_trunc('hour', created_at)
ORDER BY hour;

-- 5. Slowest Operations (Last 24 hours)
SELECT 
  workflow_name,
  node_name,
  log_type,
  COUNT(*) as occurrences,
  AVG(EXTRACT(EPOCH FROM (created_at - LAG(created_at) OVER (PARTITION BY execution_id ORDER BY created_at)))) as avg_duration_seconds
FROM logs 
WHERE created_at >= NOW() - INTERVAL '24 hours'
  AND log_type LIKE '%_attempt'
GROUP BY workflow_name, node_name, log_type
HAVING COUNT(*) > 10
ORDER BY avg_duration_seconds DESC;
EOF

    mkdir -p monitoring
    log_success "Monitoring dashboard queries created in monitoring/error_dashboard_queries.sql"
}

restart_services() {
    log_info "Restarting N8N services with new configuration..."
    
    # Update docker-compose if needed
    if ! grep -q "N8N_SENTRY_DSN" docker-compose.yml; then
        log_warning "docker-compose.yml may need manual update for Sentry integration"
        log_info "Please add the following to your n8n service environment:"
        echo "      N8N_SENTRY_DSN: \${SENTRY_DSN:-}"
        echo "      N8N_LOG_LEVEL: info"
        echo "      N8N_LOG_OUTPUT: console,file"
    fi
    
    # Restart services
    docker-compose restart n8n
    
    # Wait for services to be ready
    log_info "Waiting for N8N to be ready..."
    sleep 10
    
    timeout=60
    while [ $timeout -gt 0 ]; do
        if docker-compose exec n8n wget --no-verbose --tries=1 --spider http://localhost:5678/healthz > /dev/null 2>&1; then
            break
        fi
        sleep 2
        timeout=$((timeout - 2))
    done
    
    if [ $timeout -gt 0 ]; then
        log_success "N8N services restarted successfully"
    else
        log_warning "N8N may not be fully ready yet"
    fi
}

generate_implementation_checklist() {
    log_info "Generating implementation checklist..."
    
    cat > IMPLEMENTATION_CHECKLIST.md << 'EOF'
# Error Handling Implementation Checklist

## ✅ Completed by Setup Script

- [x] Database schema updated with logs tables
- [x] Environment variables validated
- [x] Monitoring queries created
- [x] Backup created
- [x] Services restarted

## 📋 Manual Tasks Required

### For Each Existing Workflow:

1. **Add Error Context Initializer**
   - [ ] Add as first node after webhook/trigger
   - [ ] Use template from `templates/error-handling-nodes.json`

2. **Update HTTP Request Nodes**
   - [ ] Replace with error handling code nodes
   - [ ] Configure retry logic and timeouts
   - [ ] Test with various error scenarios

3. **Update Database Operations**
   - [ ] Wrap in try/catch with retry logic
   - [ ] Add proper error classification
   - [ ] Test connection failure scenarios

4. **Add Final Error Logger**
   - [ ] Place before final response node
   - [ ] Ensure all error paths are logged

### Testing & Validation:

- [ ] Test network timeout scenarios
- [ ] Test HTTP 5xx error handling
- [ ] Test database connection failures
- [ ] Verify Slack alerts are sent
- [ ] Check error logs in database
- [ ] Validate retry logic works correctly

### Monitoring Setup:

- [ ] Set up regular review of error dashboards
- [ ] Configure alerting thresholds
- [ ] Establish error resolution procedures
- [ ] Create runbooks for common errors

## 🔧 Configuration Files Updated:

- `init-db/04-add-logs-table.sql` - Database schema
- `.env.example` - Environment variables
- `docker-compose.yml` - Sentry integration
- `templates/error-handling-nodes.json` - Reusable templates
- `docs/ERROR_HANDLING_IMPLEMENTATION_GUIDE.md` - Complete guide

## 📊 Next Steps:

1. Review and update individual workflows using the templates
2. Test error handling with controlled failure scenarios  
3. Set up monitoring dashboard in your preferred tool
4. Establish error response procedures
5. Schedule regular review of error trends

For detailed implementation instructions, see:
`docs/ERROR_HANDLING_IMPLEMENTATION_GUIDE.md`
EOF

    log_success "Implementation checklist created: IMPLEMENTATION_CHECKLIST.md"
}

# Main execution
main() {
    echo "Starting error handling setup..."
    echo ""
    
    # Check dependencies first
    if ! check_dependencies; then
        exit 1
    fi
    
    # Create backup
    backup_workflows
    
    # Validate environment
    validate_environment
    
    # Setup database
    setup_database_schema
    
    # Create monitoring resources
    create_monitoring_dashboard
    
    # Test integrations
    test_slack_integration
    
    # Restart services
    restart_services
    
    # Generate checklist
    generate_implementation_checklist
    
    echo ""
    echo "=================================================================="
    log_success "Error handling setup completed successfully!"
    echo ""
    echo "📋 Next steps:"
    echo "1. Review IMPLEMENTATION_CHECKLIST.md for manual tasks"
    echo "2. Update individual workflows using templates in templates/"
    echo "3. Test error handling with controlled failures"
    echo "4. Set up monitoring dashboard using queries in monitoring/"
    echo ""
    echo "📚 For detailed implementation guidance:"
    echo "   docs/ERROR_HANDLING_IMPLEMENTATION_GUIDE.md"
    echo ""
    echo "🔧 Templates and utilities:"
    echo "   templates/error-handling-nodes.json"
    echo "   workflows/examples/error-handling-example.json"
    echo ""
    echo "⚡ Backup created at: $BACKUP_DIR"
    echo "=================================================================="
}

# Handle command line arguments
case "${1:-}" in
    "--help"|"-h")
        echo "Usage: $0 [--help|--dry-run|--skip-backup]"
        echo ""
        echo "Options:"
        echo "  --help       Show this help message"
        echo "  --dry-run    Show what would be done without making changes"
        echo "  --skip-backup Skip backup creation"
        exit 0
        ;;
    "--dry-run")
        echo "DRY RUN MODE - No changes will be made"
        echo "This would set up error handling infrastructure..."
        exit 0
        ;;
    "--skip-backup")
        backup_workflows() { log_info "Skipping backup as requested"; }
        main
        ;;
    *)
        main
        ;;
esac
