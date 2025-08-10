# TradKeep Automation Platform - Troubleshooting Guide

## 📋 Quick Reference

| Issue Type | Urgency | First Steps | Contact |
|------------|---------|-------------|---------|
| **System Down** | 🔴 Critical | Check [Status Dashboard](#system-status) | Platform Admin |
| **Workflow Failed** | 🟡 Medium | Check [Execution Logs](#workflow-debugging) | Dev Team |
| **Content Issues** | 🟢 Low | Review [Content Guidelines](#content-validation) | Content Team |
| **API Errors** | 🟡 Medium | Check [API Status](#api-integration-issues) | Platform Admin |

---

## 🚨 Emergency Procedures

### System Completely Down

**Symptoms:**
- N8N interface not accessible
- All workflows stopped
- Database connection errors

**Immediate Actions:**
```bash
# 1. Check service status
docker-compose ps

# 2. Check logs for critical errors
docker-compose logs --tail=50

# 3. Restart services if needed
docker-compose restart

# 4. If persistent, full restart
docker-compose down
docker-compose up -d
```

**Contact:** Platform Administrator immediately

### Database Connection Lost

**Symptoms:**
- "Connection refused" errors in workflow logs
- Unable to save workflow data
- N8N shows database errors

**Recovery Steps:**
```bash
# 1. Check PostgreSQL container
docker-compose logs postgres

# 2. Restart PostgreSQL
docker-compose restart postgres

# 3. Test connection
docker-compose exec postgres psql -U n8n_user automation -c "SELECT 1;"

# 4. If data corruption suspected, restore from backup
./restore-database.sh backup_YYYYMMDD.sql
```

---

## 🔍 System Status & Health Checks

### Quick Health Check Script
```bash
#!/bin/bash
# health-check.sh

echo "=== TradKeep Automation Platform Health Check ==="
echo "Timestamp: $(date)"
echo

# Check Docker containers
echo "1. Container Status:"
docker-compose ps

# Check service endpoints
echo -e "\n2. Service Endpoints:"
curl -k -s -o /dev/null -w "N8N Interface: %{http_code}\n" https://localhost
curl -s -o /dev/null -w "Database Connection: %{http_code}\n" postgres:5432

# Check disk space
echo -e "\n3. System Resources:"
df -h / | awk 'NR==2 {print "Disk Usage: " $5}'
free -m | awk 'NR==2 {print "Memory Usage: " ($3/$2*100) "%"}'

# Check recent errors
echo -e "\n4. Recent Critical Errors:"
docker-compose logs --since="1h" | grep -i "error\|critical\|fatal" | tail -5

echo -e "\n=== Health Check Complete ==="
```

### Monitoring Checklist
- [ ] All containers running (n8n, postgres, nginx)
- [ ] N8N interface accessible at https://localhost
- [ ] Database responding to connections
- [ ] No critical errors in last hour
- [ ] Disk space <80% full
- [ ] Memory usage <90%

---

## 🔄 Workflow Debugging

### Common Workflow Issues

#### Workflow Won't Start
**Symptoms:**
- Webhook not responding
- Manual execution fails
- "Workflow not active" messages

**Solutions:**
```javascript
// 1. Check webhook URL format
const webhookUrl = "https://your-domain/webhook/workflow-name";
// Must match exactly with N8N webhook configuration

// 2. Verify workflow is active
// Go to N8N > Workflows > [Your Workflow] > Active toggle should be ON

// 3. Test webhook manually
curl -X POST https://localhost/webhook/tk-content-request \
  -H "Content-Type: application/json" \
  -d '{"topic": "Test", "contentType": "power-statements"}'
```

#### Workflow Execution Errors
**Symptoms:**
- Red error nodes in execution log
- Partial data processing
- Timeout errors

**Debugging Steps:**
1. **Check Execution History:**
   - N8N > Executions > Failed executions
   - Click on failed execution for detailed error

2. **Common Error Types:**
```javascript
// API Rate Limit
"Error: Request failed with status code 429"
// Solution: Wait and retry, or implement rate limiting

// Invalid Credentials
"Error: Authentication failed"
// Solution: Refresh API credentials in N8N settings

// Timeout Error
"Error: Request timed out"
// Solution: Increase timeout in HTTP Request node settings

// Data Validation Error
"Error: Required field missing"
// Solution: Check data transformation nodes
```

3. **Enable Debug Mode:**
```json
{
  "parameters": {
    "jsCode": "console.log('Debug data:', JSON.stringify($json, null, 2));\nreturn [$json];"
  }
}
```

#### OpenAI API Issues
**Symptoms:**
- Content generation failures
- "Model not found" errors
- Token limit exceeded

**Solutions:**
```javascript
// Check API key validity
// Go to N8N > Credentials > OpenAI_API > Test connection

// Common fixes:
const troubleshootingSteps = {
  'invalid_api_key': 'Refresh API key in OpenAI dashboard',
  'model_not_found': 'Verify model name (gpt-4, gpt-3.5-turbo)',
  'token_limit': 'Reduce prompt length or use gpt-4-32k',
  'rate_limit': 'Implement exponential backoff retry'
};
```

### Workflow Performance Optimization

#### Slow Execution Times
```javascript
// 1. Add execution timing
const startTime = Date.now();
// ... workflow logic ...
const executionTime = Date.now() - startTime;
console.log(`Execution time: ${executionTime}ms`);

// 2. Optimize database queries
// Use batch operations instead of individual inserts
const batchInsert = `
  INSERT INTO content (id, content_text, created_at) 
  VALUES ${data.map(item => `('${item.id}', '${item.text}', NOW())`).join(', ')}
`;

// 3. Implement caching for repeated operations
const cache = {};
if (cache[cacheKey]) {
  return cache[cacheKey];
}
```

---

## 🔐 API Integration Issues

### Platform API Problems

#### Twitter API Issues
```bash
# Common Twitter API errors and solutions

"Error: Forbidden" (403)
# Solution: Check tweet content for policy violations
# Verify account permissions

"Error: Duplicate content" (403)  
# Solution: Add timestamp or unique identifier to tweets

"Error: Rate limit exceeded" (429)
# Solution: Wait 15 minutes, implement rate limiting
```

#### LinkedIn API Issues
```bash
"Error: Insufficient permissions" (403)
# Solution: Reauthorize with correct scopes:
# w_member_social, r_liteprofile, r_emailaddress

"Error: Post too long" (400)
# Solution: LinkedIn posts max 3000 characters
# Implement content truncation
```

#### Instagram Graph API Issues
```bash
"Error: Media type not supported" (400)
# Solution: Verify image format (JPG, PNG only)
# Check image dimensions (min 320px)

"Error: Business account required" (403)
# Solution: Convert Instagram account to Business Account
# Connect to Facebook Business page
```

### API Credential Management

#### Refreshing Expired Tokens
```javascript
// OAuth2 token refresh pattern
async function refreshToken(credentialId) {
  try {
    const response = await httpRequest({
      method: 'POST',
      url: 'https://platform.com/oauth/token',
      data: {
        grant_type: 'refresh_token',
        refresh_token: storedRefreshToken,
        client_id: clientId,
        client_secret: clientSecret
      }
    });
    
    // Update credential in N8N
    await updateCredential(credentialId, response.data.access_token);
  } catch (error) {
    console.error('Token refresh failed:', error);
    // Alert admin for manual intervention
  }
}
```

---

## 🗄️ Database Issues

### Connection Problems

#### PostgreSQL Won't Start
```bash
# 1. Check container logs
docker-compose logs postgres

# 2. Common issues:
# - Port 5432 already in use
netstat -tulpn | grep 5432

# - Insufficient disk space
df -h

# - Corrupted data files
# Restore from backup if needed

# 3. Reset PostgreSQL data (DESTRUCTIVE)
docker-compose down
docker volume rm postgres_data
docker-compose up -d
# Then restore from backup
```

#### Query Performance Issues
```sql
-- 1. Check slow queries
SELECT query, mean_time, calls 
FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;

-- 2. Check missing indexes
SELECT schemaname, tablename, attname, n_distinct, correlation 
FROM pg_stats 
WHERE schemaname = 'public' 
  AND n_distinct > 100;

-- 3. Analyze table statistics
ANALYZE content;
ANALYZE performance_metrics;

-- 4. Rebuild indexes if needed
REINDEX INDEX CONCURRENTLY idx_content_created_at;
```

#### Data Integrity Issues
```sql
-- 1. Check for orphaned records
SELECT c.id, c.request_id 
FROM content c 
LEFT JOIN requests r ON c.request_id = r.id 
WHERE r.id IS NULL;

-- 2. Fix referential integrity
DELETE FROM content 
WHERE request_id NOT IN (SELECT id FROM requests);

-- 3. Verify constraints
SELECT constraint_name, constraint_type 
FROM information_schema.table_constraints 
WHERE table_name = 'content';
```

### Backup & Recovery

#### Database Backup Issues
```bash
# 1. Manual backup
docker-compose exec postgres pg_dump -U n8n_user automation > backup.sql

# 2. Backup fails - check permissions
docker-compose exec postgres ls -la /var/lib/postgresql/data

# 3. Automated backup script
#!/bin/bash
BACKUP_DIR="/backup"
DATE=$(date +%Y%m%d_%H%M%S)
docker-compose exec postgres pg_dump -U n8n_user automation > ${BACKUP_DIR}/automation_${DATE}.sql

# Keep only last 30 days of backups
find ${BACKUP_DIR} -name "automation_*.sql" -mtime +30 -delete
```

#### Database Recovery
```bash
# 1. Stop application
docker-compose stop n8n

# 2. Create database if needed
docker-compose exec postgres createdb -U n8n_user automation_restored

# 3. Restore from backup
docker-compose exec -T postgres psql -U n8n_user automation_restored < backup.sql

# 4. Switch database (update .env)
# N8N_DB_POSTGRESDB=automation_restored

# 5. Restart application
docker-compose start n8n
```

---

## 📧 Email & Notification Issues

### SMTP Configuration Problems

#### Email Not Sending
```javascript
// Check SMTP settings in workflow
const smtpConfig = {
  host: 'smtp.gmail.com',
  port: 587,
  secure: false, // use TLS
  auth: {
    user: 'your-email@gmail.com',
    pass: 'app-password' // Use app password, not account password
  }
};

// Test SMTP connection
const testEmail = await smtp.verify();
console.log('SMTP connection:', testEmail ? 'OK' : 'FAILED');
```

#### Gmail/Google Workspace Issues
```javascript
// Common Gmail SMTP issues:
const gmailTroubleshooting = {
  'username_password_not_accepted': 'Enable 2FA and use App Password',
  'less_secure_app_access_denied': 'Use OAuth2 instead of basic auth',
  'daily_limit_exceeded': 'Gmail has 500 emails/day limit for free accounts'
};

// Solution: Use OAuth2 authentication
const oauth2Config = {
  type: 'OAuth2',
  user: 'your-email@gmail.com',
  clientId: 'your-client-id',
  clientSecret: 'your-client-secret',
  refreshToken: 'your-refresh-token'
};
```

### Slack Integration Issues

#### Webhook Not Working
```bash
# 1. Test webhook URL manually
curl -X POST https://hooks.slack.com/services/YOUR/WEBHOOK/URL \
  -H "Content-Type: application/json" \
  -d '{"text": "Test message from troubleshooting"}'

# 2. Check webhook permissions
# Slack App > Features > Incoming Webhooks > Webhook URL

# 3. Update webhook in N8N credentials
# N8N > Credentials > Slack_Webhook > Update URL
```

#### Message Formatting Issues
```javascript
// Correct Slack message format
const slackMessage = {
  text: "Main message text",
  blocks: [
    {
      type: "section",
      text: {
        type: "mrkdwn",
        text: "*Bold text* and _italic text_"
      }
    }
  ],
  attachments: [
    {
      color: "danger", // red for errors
      fields: [
        {
          title: "Error Details",
          value: errorMessage,
          short: false
        }
      ]
    }
  ]
};
```

---

## 🎨 Content Validation Issues

### Brand Validation Failures

#### Low Brand Score
```javascript
// Debug brand validation scoring
const debugBrandScore = (content) => {
  const scores = {
    voiceConsistency: calculateVoiceScore(content),
    psychologyFocus: calculatePsychologyScore(content),
    contrarian: calculateContrarianScore(content),
    systemsLanguage: calculateSystemsScore(content)
  };
  
  console.log('Brand scores:', scores);
  
  // Provide specific feedback
  if (scores.voiceConsistency < 8) {
    console.log('❌ Voice: Add more tough love coaching tone');
  }
  if (scores.psychologyFocus < 8) {
    console.log('❌ Psychology: Focus more on mental/emotional aspects');
  }
  if (scores.contrarian < 8) {
    console.log('❌ Contrarian: Challenge more common trading assumptions');
  }
  if (scores.systemsLanguage < 8) {
    console.log('❌ Systems: Use more internal operating system language');
  }
  
  return scores;
};
```

#### Content Generation Issues
```javascript
// Common OpenAI prompt issues
const promptDebugging = {
  'generic_response': 'Add more specific TK brand context and examples',
  'wrong_tone': 'Emphasize tough love coaching approach in prompt',
  'too_technical': 'Explicitly request psychology focus over technical analysis',
  'not_contrarian': 'Include examples of common beliefs to challenge'
};

// Improved prompt structure
const improvedPrompt = `
You are creating content for TradKeep, following these strict guidelines:

VOICE: Tough love coach who challenges traders' assumptions
FOCUS: Psychology and internal systems (NOT technical analysis)
APPROACH: Contrarian - challenge what "most traders" believe
LANGUAGE: Use "internal operating system" and systems thinking

SPECIFIC REQUIREMENTS:
- Start with a contrarian statement
- Focus on psychological insights
- Provide actionable internal changes
- End with memorable takeaway

AVOID:
- Technical analysis
- Generic motivation
- Soft/gentle tone
- Market predictions
`;
```

### Content Formatting Problems

#### Platform-Specific Issues
```javascript
// Platform content validation
const platformValidation = {
  instagram: {
    maxCaptionLength: 2200,
    maxSlides: 10,
    requiredHashtags: 5,
    imageAspectRatio: '1:1'
  },
  twitter: {
    maxTweetLength: 280,
    maxThreadLength: 25,
    imageAspectRatio: '16:9'
  },
  linkedin: {
    maxPostLength: 3000,
    professionalTone: true,
    businessHashtags: required
  }
};

// Validate before publishing
function validatePlatformContent(content, platform) {
  const rules = platformValidation[platform];
  const errors = [];
  
  if (content.text?.length > rules.maxCaptionLength) {
    errors.push(`Content too long for ${platform}: ${content.text.length}/${rules.maxCaptionLength}`);
  }
  
  if (platform === 'instagram' && content.slides?.length > rules.maxSlides) {
    errors.push(`Too many slides: ${content.slides.length}/${rules.maxSlides}`);
  }
  
  return errors;
}
```

---

## 🔧 Infrastructure Issues

### Docker Problems

#### Container Won't Start
```bash
# 1. Check container logs
docker-compose logs [service-name]

# 2. Common issues and solutions:
# Port already in use
sudo lsof -i :80 -i :443 -i :5432
# Kill process using port or change docker-compose.yml ports

# Permission issues
sudo chown -R $USER:$USER ./nginx/ssl

# Disk space full
df -h
# Clean up Docker images and containers
docker system prune -a

# 3. Restart specific service
docker-compose restart nginx
```

#### SSL Certificate Issues
```bash
# 1. Check certificate validity
openssl x509 -in nginx/ssl/nginx-selfsigned.crt -text -noout

# 2. Regenerate self-signed certificate
./generate-ssl-certs.ps1 -Domain localhost

# 3. For Let's Encrypt issues
docker-compose run --rm certbot certificates
# Renew if expired
docker-compose run --rm certbot renew
```

### Performance Issues

#### High CPU Usage
```bash
# 1. Check resource usage
docker stats

# 2. Identify heavy processes
docker-compose exec n8n top

# 3. Common solutions:
# - Increase container memory limits in docker-compose.yml
# - Optimize workflow efficiency
# - Scale horizontally with load balancer
```

#### High Memory Usage
```bash
# 1. Check memory usage
free -h
docker-compose exec n8n free -h

# 2. N8N specific memory issues
# Increase N8N_MEMORY_MAX in .env file
N8N_MEMORY_MAX=4096

# 3. Database memory optimization
# Adjust PostgreSQL settings in docker-compose.yml
POSTGRES_SHARED_PRELOAD_LIBRARIES=pg_stat_statements
POSTGRES_SHARED_BUFFERS=256MB
```

---

## 📊 Monitoring & Alerting

### Log Analysis

#### Finding Specific Errors
```bash
# Search for specific error types
docker-compose logs | grep -i "error\|fatal\|exception" | tail -20

# Filter by service and time
docker-compose logs --since="2h" n8n | grep "HTTP 500"

# Monitor logs in real-time
docker-compose logs -f | grep -i "workflow.*failed"
```

#### Log Aggregation Setup
```bash
# Install log aggregation tool (optional)
# Using ELK Stack or similar for production

# Basic log rotation setup
echo '/var/log/docker-compose/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    create 0644 root root
}' | sudo tee /etc/logrotate.d/docker-compose
```

### Custom Monitoring Alerts

#### Health Check Endpoint
```javascript
// Add to N8N workflow for health monitoring
const healthCheck = async () => {
  const checks = {
    database: await testDatabaseConnection(),
    openai: await testOpenAIConnection(),
    workflows: await testWorkflowExecution(),
    disk_space: await checkDiskSpace()
  };
  
  const healthStatus = {
    status: Object.values(checks).every(check => check.healthy) ? 'healthy' : 'unhealthy',
    timestamp: new Date().toISOString(),
    checks: checks
  };
  
  // Send alert if unhealthy
  if (healthStatus.status === 'unhealthy') {
    await sendSlackAlert(`🚨 System Health Alert: ${JSON.stringify(checks)}`);
  }
  
  return healthStatus;
};
```

---

## 🆘 Emergency Contacts & Escalation

### Support Tiers

| Issue Severity | Response Time | Contact Method | Escalation |
|----------------|---------------|----------------|------------|
| **Critical** (System Down) | 15 minutes | Phone + Slack | CTO after 30 min |
| **High** (Major Feature Down) | 1 hour | Slack + Email | Team Lead after 2 hours |
| **Medium** (Performance Issues) | 4 hours | Email | Daily standup |
| **Low** (Minor Bugs) | Next business day | Ticket System | Weekly review |

### Contact Information

```
🚨 EMERGENCY HOTLINE: +1-XXX-XXX-XXXX
📧 SUPPORT EMAIL: support@tradekeep.com
💬 SLACK CHANNEL: #automation-support
🎫 TICKET SYSTEM: https://tradekeep.atlassian.net
```

### Escalation Matrix

1. **Level 1:** Development Team
   - Slack: @dev-team
   - Email: dev@tradekeep.com

2. **Level 2:** Platform Administrator
   - Slack: @platform-admin
   - Phone: +1-XXX-XXX-XXXX

3. **Level 3:** Technical Lead
   - Slack: @tech-lead
   - Email: tech-lead@tradekeep.com

4. **Level 4:** CTO/Emergency
   - Phone: +1-XXX-XXX-XXXX
   - Email: cto@tradekeep.com

---

## 📋 Troubleshooting Checklist Templates

### Pre-Issue Prevention Checklist
- [ ] All containers healthy (green status)
- [ ] Database backups current (< 24 hours old)
- [ ] API credentials valid (not expired)
- [ ] Disk space < 80% full
- [ ] Memory usage < 90%
- [ ] No critical errors in logs (last 24 hours)
- [ ] All workflows active and functional
- [ ] Monitoring alerts configured
- [ ] Team contact information current

### Issue Response Checklist
- [ ] Issue documented with timestamp
- [ ] Immediate impact assessed
- [ ] Affected users/workflows identified
- [ ] Initial troubleshooting steps completed
- [ ] Team members notified (based on severity)
- [ ] Workaround implemented (if possible)
- [ ] Root cause analysis initiated
- [ ] Resolution timeline communicated
- [ ] Fix implemented and tested
- [ ] Post-incident review scheduled

---

## 📚 Additional Resources

### Documentation Links
- [N8N Official Docs](https://docs.n8n.io/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [OpenAI API Docs](https://platform.openai.com/docs/)

### Training Materials
- Internal N8N Workflow Training Videos
- Platform Architecture Overview
- API Integration Best Practices
- Brand Voice Guidelines

### Community Support
- N8N Community Forum
- TradKeep Developer Slack
- Internal Knowledge Base

---

## 📝 Document Updates

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0 | Jan 2025 | Initial troubleshooting guide | Platform Team |

**Last Updated:** January 27, 2025  
**Next Review:** April 2025  
**Document Owner:** Platform Administration Team
