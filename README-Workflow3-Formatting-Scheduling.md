# Workflow #3: TK Formatting & Scheduling

## Overview

This workflow completes the TK content automation pipeline by handling the final step: **formatting approved content for platform-specific publishing and scheduling it for publication**.

## Workflow Flow

### 1. **Trigger: Approved Content Detection**
- **Node**: "Check for Approved Content" (PostgreSQL Poll)
- **Frequency**: Every minute
- **Query**: Selects records from `approvals` table where:
  - `approval_status = 'approved'`
  - `processed_at IS NULL` (not yet processed)
- **Sort**: By `approved_at ASC` (oldest first)
- **Limit**: 10 records per execution

### 2. **Content Retrieval**
- **Node**: "Get Content Details"
- **Function**: Retrieves the full content details from the `content` table using the `content_id` from the approval record

### 3. **Data Preparation**
- **Node**: "Prepare for TK Content Formatter"
- **Function**: 
  - Extracts content, platform, and metadata
  - Prepares data structure for the TK Content Formatter
  - Passes through approval tracking information

### 4. **Content Formatting**
- **Node**: "TK Content Formatter" *(existing node from Workflow #1)*
- **Function**: 
  - Formats content for Instagram (carousel), Twitter (thread), or LinkedIn (professional post)
  - Calculates optimal scheduling time based on platform best practices
  - **Instagram**: 9AM, 12PM, 3PM, 6PM
  - **Twitter**: 8AM, 11AM, 2PM, 5PM, 8PM  
  - **LinkedIn**: 8AM, 12PM, 5PM

### 5. **Database Storage**
- **Node**: "Insert Formatted Content"
- **Function**: Inserts formatted content into `content` table with:
  - `scheduled_at` timestamp
  - Formatted payload in `content_html` field
  - Platform-specific metadata
  - `is_final = true`

### 6. **Platform Routing**
- **Nodes**: "Platform Router" → "Twitter Check"
- **Function**: Routes to appropriate platform-specific publishing node

### 7. **Platform-Specific Publishing**
- **Instagram**: Meta Business API (placeholder)
- **Twitter**: Twitter API v2 (placeholder)
- **LinkedIn**: LinkedIn API (placeholder)
- **Function**: 
  - Schedules content for publication
  - Returns platform-specific post IDs
  - Handles platform-specific formatting requirements

### 8. **Publishing Logs**
- **Node**: "Log Publishing Activity"
- **Function**: Creates record in `publishing_logs` table with:
  - `content_id`, `platform`, `post_id`
  - `status = 'scheduled'`
  - `scheduled_at` timestamp
  - Complete API response metadata

### 9. **Status Updates**
- **Node**: "Update Status to Published"
- **Function**: Updates `publishing_logs.status = 'published'`

### 10. **Mark as Processed**
- **Node**: "Mark Approval as Processed"
- **Function**: Updates `approvals` table with:
  - `processed_at` timestamp
  - `processing_status = 'completed'`
  - Links to published content and publishing log

## Database Schema Requirements

### Required Tables

```sql
-- Approvals table (existing)
ALTER TABLE approvals ADD COLUMN IF NOT EXISTS processed_at TIMESTAMP;
ALTER TABLE approvals ADD COLUMN IF NOT EXISTS processing_status VARCHAR(50);
ALTER TABLE approvals ADD COLUMN IF NOT EXISTS published_content_id INTEGER;
ALTER TABLE approvals ADD COLUMN IF NOT EXISTS publishing_log_id INTEGER;

-- Publishing logs table (new)
CREATE TABLE IF NOT EXISTS publishing_logs (
    id SERIAL PRIMARY KEY,
    content_id INTEGER NOT NULL REFERENCES content(id),
    platform VARCHAR(50) NOT NULL,
    post_id VARCHAR(255),
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    scheduled_at TIMESTAMP,
    published_at TIMESTAMP,
    metadata JSONB,
    attempt_count INTEGER DEFAULT 1,
    success BOOLEAN DEFAULT false,
    error_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Content table (existing - add scheduled_at if missing)
ALTER TABLE content ADD COLUMN IF NOT EXISTS scheduled_at TIMESTAMP;
```

## Integration with Existing Workflows

### **Workflow #1** → **Workflow #2** → **Workflow #3**

1. **Content Generation** (Workflow #1) creates content and calls validation
2. **Validation & Approval** (Workflow #2) processes approval/rejection
   - Auto-approved content: `approvals.approval_status = 'approved'`
   - Human-approved content: Via Slack → `approvals.approval_status = 'approved'`
3. **Formatting & Scheduling** (Workflow #3) ← **TRIGGERS HERE**
   - Detects approved content
   - Formats and schedules publication
   - Updates all tracking records

## Production Setup

### 1. **Replace Placeholder Nodes**

The current workflow includes placeholder nodes for social media APIs. Replace these with actual n8n nodes:

#### Instagram (Meta Business API)
```javascript
// Replace "Publish to Instagram" code node with:
// - Instagram Business API node
// - Configure with Facebook App credentials
// - Use Meta Business API to create carousel posts
```

#### Twitter (API v2)
```javascript
// Replace "Publish to Twitter" code node with:
// - Twitter API v2 node  
// - Configure with Twitter Developer credentials
// - Handle thread creation and scheduling
```

#### LinkedIn (Company API)
```javascript
// Replace "Publish to LinkedIn" code node with:
// - LinkedIn API node
// - Configure with LinkedIn Developer credentials
// - Use Company Page API for business posting
```

### 2. **Alternative: Buffer/Later Integration**

For easier social media management, consider using Buffer or Later API:

```javascript
// Buffer API Integration
const bufferResponse = await axios.post('https://api.bufferapp.com/1/updates/create.json', {
    text: formattedContent.content,
    media: formattedContent.media,
    scheduled_at: scheduledTime,
    profile_ids: [bufferProfileId]
}, {
    headers: { 'Authorization': `Bearer ${bufferAccessToken}` }
});
```

### 3. **Credentials Setup**

Configure the following credentials in n8n:

- **PostgreSQL**: `postgres-creds`
- **Instagram Business API**: `meta-business-api-creds`
- **Twitter API v2**: `twitter-api-v2-creds`  
- **LinkedIn API**: `linkedin-api-creds`
- **Buffer API** (optional): `buffer-api-creds`

### 4. **Error Handling & Retry Logic**

Add error handling nodes after each API call:

```javascript
// Error handling example
if (apiResponse.error) {
    // Log error to publishing_logs
    await updatePublishingLog(logId, {
        status: 'failed',
        error_message: apiResponse.error,
        attempt_count: attempt_count + 1
    });
    
    // Retry logic for temporary failures
    if (attempt_count < 3 && isTemporaryError(apiResponse.error)) {
        // Schedule retry
        return scheduleRetry(contentId, platform, attempt_count + 1);
    }
}
```

## Monitoring & Analytics

### Key Metrics to Track

1. **Processing Rate**: Approved content → Published content
2. **Platform Success Rate**: Success/failure by platform
3. **Scheduling Accuracy**: On-time publication rate
4. **Error Patterns**: Common failure points

### Monitoring Queries

```sql
-- Pending approvals waiting for processing
SELECT COUNT(*) as pending_count 
FROM approvals 
WHERE approval_status = 'approved' AND processed_at IS NULL;

-- Publishing success rate by platform
SELECT 
    platform,
    COUNT(*) as total_attempts,
    SUM(CASE WHEN success = true THEN 1 ELSE 0 END) as successful,
    ROUND(100.0 * SUM(CASE WHEN success = true THEN 1 ELSE 0 END) / COUNT(*), 2) as success_rate
FROM publishing_logs 
WHERE created_at > NOW() - INTERVAL '24 hours'
GROUP BY platform;

-- Content pipeline status overview
SELECT 
    'Generated' as stage, COUNT(*) as count FROM content WHERE is_final = true
UNION ALL
SELECT 
    'Approved' as stage, COUNT(*) as count FROM approvals WHERE approval_status = 'approved'
UNION ALL  
SELECT 
    'Published' as stage, COUNT(*) as count FROM publishing_logs WHERE success = true;
```

## Testing

### 1. **Manual Testing**
1. Create test content that gets approved
2. Monitor workflow execution logs
3. Verify database records are created correctly
4. Check platform-specific formatting

### 2. **Integration Testing**  
1. End-to-end test: Request → Generation → Approval → Publishing
2. Test error scenarios and retry logic
3. Verify scheduling accuracy

### 3. **Platform Testing**
- Test with actual social media accounts
- Verify post formatting and scheduling
- Check returned post IDs are captured correctly

## Deployment Checklist

- [ ] Database schema updated with new tables/columns
- [ ] Workflow imported and credentials configured
- [ ] Social media API nodes configured (replace placeholders)
- [ ] Error handling and retry logic implemented  
- [ ] Monitoring queries and dashboards set up
- [ ] End-to-end testing completed
- [ ] Workflow activated in n8n

## Support & Troubleshooting

### Common Issues

1. **Workflow not triggering**: Check PostgreSQL polling configuration
2. **API failures**: Verify credentials and API quotas
3. **Scheduling issues**: Check timezone configurations
4. **Duplicate processing**: Ensure `processed_at` field is being set correctly

### Debug Mode

Enable debug logging by adding debug nodes after each major step to track data flow and identify bottlenecks.

---

**Status**: Ready for production deployment after API node configuration
**Dependencies**: Workflows #1 and #2, PostgreSQL database, Social media API credentials
**Estimated Setup Time**: 2-3 hours (including API configurations)
