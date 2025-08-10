# 🧯 Global Error Handling & Monitoring Implementation Guide

This guide provides step-by-step instructions for implementing comprehensive error handling and monitoring across all n8n workflows.

## 📋 Overview

### What
A unified, configurable framework for capturing, retrying, and alerting on errors across all workflows.

### Why
To reduce MTTR, prevent silent failures, and give operators clear, actionable visibility into failures.

This implementation provides:
1. **Try/Catch wrapping** for all risky operations
2. **Database logging** of all errors and operations
3. **Slack alerts** with execution links
4. **Auto-retry logic** (3 times for HTTP 5xx, 2 times for DB errors)
5. **Sentry integration** for stack trace monitoring

## 🗃️ Database Schema

The error handling system uses the following tables:

### 1. Logs Table (`logs`)
```sql
-- Primary logging table for all system events
CREATE TABLE logs (
    id UUID PRIMARY KEY,
    request_id UUID,           -- Links to requests table
    execution_id VARCHAR(255), -- N8N execution ID
    workflow_id VARCHAR(255),  -- N8N workflow ID
    workflow_name VARCHAR(255),
    node_id VARCHAR(255),      -- N8N node ID
    node_name VARCHAR(255),    -- Human readable node name
    log_level VARCHAR(20),     -- 'error', 'warn', 'info', 'debug'
    log_type VARCHAR(50),      -- 'http_error', 'db_error', 'retry_attempt', etc.
    message TEXT,              -- Human readable message
    error_code VARCHAR(50),    -- HTTP_500, VALIDATION_FAIL, etc.
    error_details JSONB,       -- Stack traces, response data, etc.
    context_data JSONB,        -- Request data, node inputs, etc.
    retry_count INTEGER,       -- Number of retries attempted
    max_retries INTEGER,       -- Maximum retries configured
    is_retryable BOOLEAN,      -- Whether error can be retried
    resolution_status VARCHAR(50), -- 'open', 'resolved', 'ignored'
    created_at TIMESTAMP WITH TIME ZONE
);
```

### 2. Error Configuration (`error_config`)
```sql
-- Configurable error handling rules per workflow/node
CREATE TABLE error_config (
    id UUID PRIMARY KEY,
    workflow_id VARCHAR(255),   -- '*' for global rules
    node_id VARCHAR(255),       -- NULL for workflow-level rules
    error_type VARCHAR(50),     -- 'http_5xx', 'timeout', etc.
    retry_enabled BOOLEAN,
    max_retries INTEGER,
    retry_delay_seconds INTEGER,
    slack_notifications BOOLEAN,
    email_notifications BOOLEAN,
    created_at TIMESTAMP WITH TIME ZONE
);
```

## 🚀 Quick Start Implementation

### Step 1: Update Docker Compose

Add Sentry integration to your `docker-compose.yml`:

```yaml
environment:
  # ... existing config ...
  
  # Sentry Integration for Error Tracking
  N8N_SENTRY_DSN: ${SENTRY_DSN:-}
  N8N_LOG_LEVEL: info
  N8N_LOG_OUTPUT: console,file
  N8N_LOG_FILE_COUNT_MAX: 10
  N8N_LOG_FILE_SIZE_MAX: 16
```

### Step 2: Configure Environment Variables

Update your `.env` file:

```bash
# Sentry Configuration
SENTRY_DSN=https://your-sentry-dsn@sentry.io/project-id

# Slack Configuration
SLACK_ERROR_CHANNEL=#automation-alerts
SLACK_BOT_TOKEN=xoxb-your-slack-bot-token

# Error Handling Configuration
ENABLE_ERROR_TRACKING=true
ENABLE_SLACK_ALERTS=true
DEFAULT_MAX_RETRIES=3
DEFAULT_RETRY_DELAY=5000
```

### Step 3: Initialize Database Schema

Run the database migration:

```bash
docker-compose exec postgres psql -U n8n_user -d automation -f /docker-entrypoint-initdb.d/04-add-logs-table.sql
```

### Step 4: Update Existing Workflows

For each existing workflow:

1. **Add Error Context Initializer** as the first node after webhook/trigger
2. **Replace HTTP Request nodes** with error handling versions
3. **Replace database operations** with retry logic
4. **Add Final Error Logger** before response nodes

## 🔧 Implementation Templates

### Template 1: Global Error Context Initializer

**Node Type:** Code  
**Position:** First node after webhook/trigger  
**Purpose:** Initialize error tracking context

```javascript
// Global Error Context Initializer
const crypto = require('crypto');

const request_id = $json.request_id || crypto.randomUUID();
const execution_id = $executionId;
const workflow_id = $workflow.id;
const workflow_name = $workflow.name;
const timestamp = new Date().toISOString();

const errorContext = {
  request_id,
  execution_id,
  workflow_id,
  workflow_name,
  timestamp,
  environment: process.env.NODE_ENV || 'production'
};

console.log('WORKFLOW_START:', errorContext);
return [{ json: { ...errorContext, ...($json || {}) } }];
```

### Template 2: HTTP Request with Error Handling

**Node Type:** Code  
**Position:** Replace existing HTTP Request nodes  
**Purpose:** HTTP calls with retry and error logging

```javascript
// HTTP Request with comprehensive error handling
async function makeHttpRequestWithRetry(options) {
  const { url, method = 'GET', headers = {}, body = null, maxRetries = 3 } = options;
  const { request_id, execution_id, workflow_id, workflow_name } = $json;
  
  let attempt = 0;
  let lastError = null;

  while (attempt <= maxRetries) {
    try {
      const response = await fetch(url, {
        method,
        headers: { 'Content-Type': 'application/json', ...headers },
        body: body ? JSON.stringify(body) : undefined
      });

      if (!response.ok) {
        const error = new Error(`HTTP ${response.status}: ${response.statusText}`);
        error.status = response.status;
        throw error;
      }

      const result = await response.json();
      return { success: true, data: result, attempts: attempt + 1 };

    } catch (error) {
      lastError = error;
      attempt++;

      // Log error to database
      await logError(error, attempt, maxRetries);

      // Check if retryable
      if (attempt <= maxRetries && isRetryable(error)) {
        const delay = 5000 * Math.pow(2, attempt - 1);
        await new Promise(resolve => setTimeout(resolve, delay));
        continue;
      }

      // Send Slack alert on final failure
      if (attempt > maxRetries || !isRetryable(error)) {
        await sendSlackAlert(error);
        throw lastError;
      }
    }
  }
}

function isRetryable(error) {
  const retryableStatusCodes = [429, 500, 502, 503, 504, 408];
  const retryableCodes = ['ECONNRESET', 'ETIMEDOUT', 'ENOTFOUND'];
  
  return retryableStatusCodes.includes(error.status) || 
         retryableCodes.includes(error.code);
}

// Execute the request
const result = await makeHttpRequestWithRetry({
  url: $json.url || 'https://api.example.com/endpoint',
  method: $json.method || 'GET',
  headers: $json.headers || {},
  body: $json.body
});

return [{ json: { ...$json, http_result: result } }];
```

### Template 3: Database Logger Node

**Node Type:** Postgres  
**Position:** After each major operation  
**Purpose:** Log all operations to database

**Query:**
```sql
INSERT INTO logs (
  request_id, execution_id, workflow_id, workflow_name, 
  node_id, node_name, log_level, log_type, message, 
  error_code, error_details, context_data, retry_count, 
  max_retries, is_retryable, created_at
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, NOW()
)
```

**Parameters:**
```json
{
  "request_id": "={{ $json.request_id }}",
  "execution_id": "={{ $json.execution_id }}",
  "workflow_id": "={{ $json.workflow_id }}",
  "workflow_name": "={{ $json.workflow_name }}",
  "node_id": "={{ $node.name }}",
  "node_name": "={{ $node.displayName }}",
  "log_level": "info",
  "log_type": "operation_success",
  "message": "Operation completed successfully",
  "error_code": null,
  "error_details": null,
  "context_data": "={{ JSON.stringify($json) }}",
  "retry_count": 0,
  "max_retries": 0,
  "is_retryable": false
}
```

### Template 4: Slack Alert Node

**Node Type:** Slack  
**Position:** After error detection  
**Purpose:** Send formatted error alerts

**Message:**
```json
{
  "channel": "#automation-alerts",
  "blocks": [
    {
      "type": "header",
      "text": {
        "type": "plain_text",
        "text": "🚨 Workflow Error Alert"
      }
    },
    {
      "type": "section",
      "fields": [
        {
          "type": "mrkdwn",
          "text": "*Workflow:* {{ $json.workflow_name }}"
        },
        {
          "type": "mrkdwn",
          "text": "*Node:* {{ $node.displayName }}"
        },
        {
          "type": "mrkdwn",
          "text": "*Error:* {{ $json.error_message }}"
        },
        {
          "type": "mrkdwn",
          "text": "*Attempts:* {{ $json.retry_count + 1 }}"
        }
      ]
    },
    {
      "type": "actions",
      "elements": [
        {
          "type": "button",
          "text": {
            "type": "plain_text",
            "text": "View Execution"
          },
          "url": "https://{{ $env.N8N_HOST }}/workflow/{{ $json.workflow_id }}/executions/{{ $json.execution_id }}",
          "style": "danger"
        }
      ]
    }
  ]
}
```

## 🔄 Retrofit Existing Workflows

### Example: Updating TK Content Generator

**Original Flow:**
```
Webhook → Topic Analysis → Prompt Builder → OpenAI → Validator → Response
```

**Updated Flow:**
```
Webhook → Error Context → Try(Topic Analysis) → Log → Try(Prompt Builder) → Log → Try(OpenAI) → Log → Try(Validator) → Log → Final Logger → Response
```

### Step-by-step Retrofit Process:

1. **Backup existing workflow**
   ```bash
   cp tk-content-generator.json tk-content-generator-backup.json
   ```

2. **Add Error Context node** after webhook

3. **Wrap each risky node** with try/catch logic:
   ```javascript
   // Example for OpenAI node
   try {
     const openaiResult = await makeOpenAIRequest();
     return [{ json: { ...$json, openai_result: openaiResult, success: true } }];
   } catch (error) {
     await logError(error);
     await sendSlackAlert(error);
     return [{ json: { ...$json, openai_error: error.message, success: false } }];
   }
   ```

4. **Add database logging** after each operation

5. **Add conditional routing** based on success/failure

6. **Test thoroughly** with various error scenarios

## 📊 Monitoring & Analytics

### Error Dashboard Queries

**Error Rate by Workflow:**
```sql
SELECT 
  workflow_name,
  COUNT(*) as total_executions,
  COUNT(*) FILTER (WHERE log_level = 'error') as error_count,
  ROUND(COUNT(*) FILTER (WHERE log_level = 'error')::numeric / COUNT(*) * 100, 2) as error_rate_percent
FROM logs 
WHERE created_at >= NOW() - INTERVAL '24 hours'
GROUP BY workflow_name
ORDER BY error_rate_percent DESC;
```

**Most Common Errors:**
```sql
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
```

**Retry Success Rate:**
```sql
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
```

## 🎯 Best Practices

### 1. Error Classification
- **Retryable:** Network timeouts, 5xx errors, temporary DB connection issues
- **Non-retryable:** 4xx client errors, validation failures, authentication issues

### 2. Retry Strategy
- **HTTP Requests:** Max 3 retries with exponential backoff (5s, 10s, 20s)
- **Database Operations:** Max 2 retries with fixed 1s delay
- **External APIs:** Respect rate limits with longer delays

### 3. Logging Levels
- **ERROR:** Unrecoverable failures that stop workflow execution
- **WARN:** Recoverable errors during retry attempts
- **INFO:** Successful operations and recoveries
- **DEBUG:** Detailed diagnostic information

### 4. Alert Routing
- **Critical Errors:** Immediate Slack alerts + email escalation
- **Recoverable Errors:** Slack alerts after final retry failure
- **High Error Rates:** Daily summary alerts

### 5. Performance Considerations
- Batch log insertions when possible
- Use async logging to avoid blocking workflow execution
- Set up log retention policies (30 days recommended)

## 🔍 Testing & Validation

### Test Scenarios

1. **Network Timeout Simulation**
   ```bash
   curl -X POST http://your-n8n-instance/webhook/error-test \
        -H "Content-Type: application/json" \
        -d '{"test_type": "timeout", "delay": 35000}'
   ```

2. **HTTP 500 Error Simulation**
   ```bash
   curl -X POST http://your-n8n-instance/webhook/error-test \
        -H "Content-Type: application/json" \
        -d '{"test_type": "server_error", "status": 500}'
   ```

3. **Database Connection Error**
   ```bash
   # Temporarily stop postgres container
   docker-compose stop postgres
   # Run workflow that uses database
   # Restart postgres
   docker-compose start postgres
   ```

### Validation Checklist

- [ ] All workflows have error context initialization
- [ ] HTTP requests include retry logic
- [ ] Database operations handle connection failures
- [ ] Slack alerts are properly formatted
- [ ] Error logs contain sufficient debugging information
- [ ] Retry attempts are logged with appropriate levels
- [ ] Final error status is logged for all workflows
- [ ] Sentry integration captures stack traces

## 🚨 Troubleshooting

### Common Issues

1. **Logs not appearing in database**
   - Check database connection credentials
   - Verify logs table exists and has correct permissions
   - Check n8n execution logs for SQL errors

2. **Slack alerts not sending**
   - Verify SLACK_BOT_TOKEN is correct
   - Check channel permissions for the bot
   - Verify webhook URLs and channels exist

3. **Retries not working**
   - Check error classification logic
   - Verify retry delay configurations
   - Look for infinite retry loops

4. **Sentry not capturing errors**
   - Verify SENTRY_DSN is correct
   - Check n8n version compatibility
   - Ensure errors are properly thrown (not caught)

### Debug Commands

```bash
# Check database logs
docker-compose exec postgres psql -U n8n_user -d automation -c "SELECT * FROM logs WHERE created_at >= NOW() - INTERVAL '1 hour' ORDER BY created_at DESC LIMIT 10;"

# Check n8n logs
docker-compose logs n8n --tail 50

# Test Slack webhook
curl -X POST https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK \
     -H 'Content-Type: application/json' \
     -d '{"text": "Test message from error handling system"}'
```

## 📈 Performance Impact

Expected performance impact of error handling:

- **Execution Time:** +50-100ms per workflow (logging overhead)
- **Database Size:** ~1KB per execution (log entries)
- **Memory Usage:** Minimal additional memory for error context
- **Network:** Additional requests for Slack alerts (only on errors)

## 🔐 Security Considerations

- **Sensitive Data:** Never log credentials, API keys, or PII in error details
- **Stack Traces:** Sanitize stack traces before sending to external services
- **Database Access:** Use read-only database user for monitoring queries
- **Webhook Security:** Validate webhook signatures for external alerts

---

## 📞 Support & Maintenance

This error handling system should be reviewed and maintained regularly:

- **Weekly:** Review error trends and adjust retry configurations
- **Monthly:** Clean up old log entries and optimize database performance
- **Quarterly:** Review and update error classification rules
- **Annually:** Evaluate and upgrade monitoring tools and integrations
