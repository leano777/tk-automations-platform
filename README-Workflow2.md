# TK Content Validation & Human Approval System - Workflow #2

## Overview

This system implements Step 4 of the broader plan: **Content Validation & Human Approval**. It splits the validation logic into its own callable workflow that handles both automatic approval and human approval workflows with Slack integration.

## System Architecture

### Main Components

1. **TK Brand Content Generator v2** - Enhanced content generation with validation integration
2. **TK Content Validation & Human Approval** - Core validation and approval routing workflow  
3. **TK Slack Approval Button Handler** - Handles Slack button interactions

### Workflow Flow

```
Content Request → Content Generation → Validation → Approval Decision
                                                        ↓
                                    ┌─────────────────────┴─────────────────────┐
                                    ▼                                           ▼
                            Auto-Approved                              Human Approval Needed
                                    ↓                                           ↓
                        Store → Approvals DB                          Slack Message + DB Record
                                    ↓                                           ↓
                              Return Success                          Wait for Human Action
                                                                              ↓
                                                                    ┌─────────┴─────────┐
                                                                    ▼                   ▼
                                                            Approve Anyway        Regenerate
                                                                    ↓                   ↓
                                                            Update DB + Slack   Trigger New Generation
```

## Database Integration

### Tables Used

1. **content** - Stores generated content with metadata
2. **approvals** - Tracks approval status and workflow state

### Key Fields Added/Used

- `auto_approved` equivalent through `approver_id = 'system_auto_approval'`
- `status` → `approval_status` (approved/needs_revision/regeneration_requested)
- `approval_token` for linking Slack interactions
- Content JSON attached through `content_html` field

## Webhook Endpoints

### 1. Content Generation (Main Entry Point)
- **Endpoint**: `/webhook/tk-content-request`
- **Method**: POST
- **Payload**:
```json
{
  "topic": "discipline in trading",
  "contentType": "deep-educational", 
  "platform": "instagram",
  "urgency": "normal",
  "revision_context": {
    "is_revision": true,
    "feedback": ["Add more contrarian elements"],
    "revised_by": "john_doe"
  }
}
```

### 2. Validation Results (Internal)
- **Endpoint**: `/webhook/tk-validation-result`
- **Method**: POST
- **Usage**: Called by content generator to process validation results

### 3. Slack Button Callbacks
- **Endpoint**: `/webhook/slack-approval-callback`
- **Method**: POST
- **Usage**: Handles Slack button interactions (Approve/Regenerate)

## Slack Integration

### Approval Message Format

The system sends rich Slack messages with:

- **Header**: Content validation status
- **Content Preview**: First 500 characters of generated content
- **Validation Scores**: Breakdown of scoring criteria
- **Feedback**: Specific improvement areas
- **Action Buttons**:
  - ✅ **Approve Anyway** - Manually approves content
  - 🔄 **Regenerate** - Triggers regeneration with feedback

### Slack App Configuration Requirements

1. **Bot Token Scopes**:
   - `chat:write`
   - `chat:write.public`
   - `channels:history`
   - `groups:history`

2. **Interactive Components**:
   - Request URL: `https://your-n8n-instance.com/webhook/slack-approval-callback`

3. **Channel Setup**:
   - Create `#content-approval` channel
   - Add your bot to the channel

## Decision Paths

### TRUE Path (Auto-Approved)
When validation score ≥ 8:

1. **Store Content**: Insert into `content` table with `is_final = true`
2. **Record Approval**: Insert into `approvals` with:
   - `approval_status = 'approved'`
   - `approver_id = 'system_auto_approval'` 
   - `auto_approved = true` (implicit)
3. **Return Success**: HTTP 200 with content ready for publishing

### FALSE Path (Human Approval Needed)
When validation score < 8:

1. **Send Slack Message**: Rich message with approval buttons
2. **Store Pending Content**: Insert into `content` with `is_final = false`
3. **Record Pending Approval**: Insert into `approvals` with:
   - `approval_status = 'needs_revision'`
   - `comments = validation_feedback`
   - `approval_token = unique_id`
4. **Return Pending**: HTTP 202 indicating human approval needed

## Regeneration Sub-Workflow

### Trigger Conditions
- User clicks "🔄 Regenerate" button in Slack
- System calls original workflow with `urgency = 'revision'`

### Revision Context
```json
{
  "revision_context": {
    "is_revision": true,
    "original_request_id": "uuid",
    "approval_id": "uuid", 
    "feedback": ["specific feedback items"],
    "revision_reason": "Manual regeneration requested via Slack",
    "revised_by": "slack_username",
    "revised_at": "2024-01-01T12:00:00Z"
  }
}
```

### Enhanced Prompt Handling
The system automatically appends revision instructions to the AI prompt:

```
**REVISION REQUEST:**
This is a content revision requested by john_doe.
Reason: Manual regeneration requested via Slack

Previous feedback to address:
• Add more contrarian elements that challenge common trading assumptions
• Include more TK systems language and internal operating system references

Please create improved content that specifically addresses the above feedback while maintaining TK brand voice.
```

## Installation & Setup

### 1. Database Setup
Run the existing database schema from `init-db/01-create-tables.sql`

### 2. Import Workflows

Import these workflows into your n8n instance:

```bash
# Production workflows
/workflows/production/tk-brand-content-generator-v2.json
/workflows/production/tk-content-validation-approval.json  
/workflows/production/tk-slack-approval-handler.json
```

### 3. Configure Credentials

Set up these credentials in n8n:

- **postgres-creds**: PostgreSQL database connection
- **openai-creds**: OpenAI API key for content generation
- **slack-oauth-creds**: Slack OAuth2 credentials

### 4. Update Webhook URLs

Replace `https://your-n8n-instance.com` with your actual n8n instance URL in:

- `tk-brand-content-generator-v2.json` (validation workflow call)
- `tk-slack-approval-handler.json` (regeneration trigger)

### 5. Slack Channel Setup

1. Create `#content-approval` channel
2. Add your Slack bot to the channel
3. Update channel ID in `tk-content-validation-approval.json` if different

## Testing

### Test Auto-Approval
```bash
curl -X POST https://your-n8n-instance.com/webhook/tk-content-request \
  -H "Content-Type: application/json" \
  -d '{
    "topic": "discipline and internal systems are key to trading success",
    "contentType": "deep-educational",
    "platform": "instagram",
    "urgency": "normal"
  }'
```

### Test Human Approval Flow
```bash
curl -X POST https://your-n8n-instance.com/webhook/tk-content-request \
  -H "Content-Type: application/json" \
  -d '{
    "topic": "make money fast with this strategy",
    "contentType": "deep-educational", 
    "platform": "instagram",
    "urgency": "normal"
  }'
```

## Response Formats

### Auto-Approved Response (200)
```json
{
  "success": true,
  "status": "auto_approved",
  "content_id": "uuid",
  "approval_id": "uuid",
  "message": "Content automatically approved and ready for publishing"
}
```

### Human Approval Needed (202)
```json
{
  "success": true,
  "status": "pending_human_approval", 
  "content_id": "uuid",
  "approval_id": "uuid",
  "slack_message_sent": true,
  "message": "Content sent for human approval via Slack"
}
```

## Monitoring & Analytics

### Key Metrics to Track

1. **Auto-Approval Rate**: Percentage of content auto-approved
2. **Human Approval Response Time**: Time from Slack message to action
3. **Regeneration Rate**: Percentage of content requiring regeneration
4. **Validation Score Distribution**: Distribution of scores by content type

### Database Queries

```sql
-- Auto-approval rate by day
SELECT 
  DATE(created_at) as date,
  COUNT(*) as total_requests,
  SUM(CASE WHEN approver_id = 'system_auto_approval' THEN 1 ELSE 0 END) as auto_approved,
  ROUND(100.0 * SUM(CASE WHEN approver_id = 'system_auto_approval' THEN 1 ELSE 0 END) / COUNT(*), 2) as auto_approval_rate
FROM approvals 
GROUP BY DATE(created_at)
ORDER BY date DESC;

-- Average validation scores
SELECT 
  JSON_EXTRACT(metadata, '$.validation_scores.overall') as score,
  COUNT(*) as count
FROM content 
WHERE JSON_EXTRACT(metadata, '$.validation_scores') IS NOT NULL
GROUP BY JSON_EXTRACT(metadata, '$.validation_scores.overall')
ORDER BY score DESC;
```

## Troubleshooting

### Common Issues

1. **Slack Messages Not Sending**
   - Check Slack OAuth2 credentials
   - Verify bot is in #content-approval channel
   - Check channel ID matches workflow configuration

2. **Database Connection Errors**
   - Verify PostgreSQL credentials
   - Check database connectivity from n8n instance
   - Ensure required tables exist

3. **Regeneration Not Working**
   - Verify webhook URLs are correct
   - Check if revision context is properly formatted
   - Ensure original workflow can handle revision requests

4. **Auto-Approval Not Working**
   - Check validation scoring logic
   - Verify content meets quality thresholds
   - Review validation criteria configuration

## Security Considerations

1. **Webhook Security**: Consider adding authentication headers
2. **Database Access**: Use limited-privilege database users
3. **Slack Tokens**: Rotate OAuth tokens regularly
4. **Content Sanitization**: Validate all input parameters

---

This completes the implementation of Workflow #2 - Content Validation & Human Approval system with full Slack integration, database tracking, and regeneration capabilities.
