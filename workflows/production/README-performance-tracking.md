# TK Performance Tracking Workflow - Documentation

## Overview
**Workflow #4** - Daily performance metrics collection and weekly reporting system for published social media content.

## Workflow Features

### 🕒 **Daily Metrics Collection**
- **Trigger**: Daily at 8:00 AM (configurable cron)
- **Process**: Automatically collects performance metrics from published posts
- **Platforms Supported**: Instagram, Twitter, LinkedIn, Facebook
- **Metrics Collected**: Likes, comments, shares, reach, impressions, CTR

### 📊 **Weekly Performance Reports**
- **Trigger**: Every Monday at 9:00 AM
- **Slack Integration**: Automated weekly summary posted to team Slack
- **CSV Export**: Detailed metrics saved to `/docs/metrics/`
- **Analytics**: Aggregated performance data with trends

## Database Requirements

### Missing Field Addition
Before deploying this workflow, you need to add the `metrics_collected` field to the `publishing_logs` table:

```sql
-- Run this migration first
-- File: init-db/02-add-metrics-collected.sql

ALTER TABLE publishing_logs 
ADD COLUMN metrics_collected BOOLEAN DEFAULT false;

CREATE INDEX idx_publishing_logs_metrics_collected 
ON publishing_logs(metrics_collected, published_at) 
WHERE metrics_collected = false;
```

## Platform API Configuration

### Instagram (Meta Business API)
- **Required Credential**: `Meta_API`
- **Permissions**: `instagram_basic`, `pages_read_engagement`
- **Endpoint**: `graph.facebook.com/v18.0/{post-id}`
- **Metrics**: Likes, comments, shares, reach, impressions, saves

### Twitter (API v2)
- **Required Credential**: `Twitter_API`
- **Permissions**: Read access, metrics access
- **Endpoint**: `api.twitter.com/v2/tweets/{tweet-id}`
- **Metrics**: Likes, retweets, replies, quotes, impressions

### LinkedIn (Marketing API)
- **Required Credential**: `LinkedIn_API`
- **Permissions**: `r_liteprofile`, `w_member_social`
- **Endpoint**: `api.linkedin.com/v2/socialActions/{post-id}`
- **Metrics**: Likes, comments, shares, clicks, impressions

### Facebook (Graph API)
- **Required Credential**: `Meta_API`
- **Permissions**: `pages_read_engagement`, `pages_show_list`
- **Endpoint**: `graph.facebook.com/v18.0/{post-id}`
- **Metrics**: Likes, comments, shares, reactions, reach, impressions

## Workflow Components

### 1. Daily Performance Collection
```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Cron Trigger  │    │  Query Published │    │  Platform API   │
│   (Daily 8AM)   │────│  Posts Needing   │────│  Collection     │
│                 │    │  Metrics         │    │                 │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │                       │
                                ▼                       ▼
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Mark as       │    │  Store Metrics   │    │  Parse Platform │
│   Collected     │◄───│  in Database     │◄───│  Responses      │
│                 │    │                  │    │                 │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

### 2. Weekly Reporting System
```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Cron Trigger  │    │  Aggregate       │    │  Generate       │
│   (Mon 9AM)     │────│  Weekly          │────│  Report         │
│                 │    │  Analytics       │    │  & CSV          │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                                        │
                               ┌─────────────────┐      │
                               │   Save CSV to   │◄─────┤
                               │  /docs/metrics  │      │
                               └─────────────────┘      │
                                                        ▼
                               ┌─────────────────┐
                               │  Post Summary   │
                               │   to Slack      │
                               └─────────────────┘
```

## Key Features

### ✅ **Automated Data Collection**
- Queries `publishing_logs` for posts with `metrics_collected = false`
- Only processes posts published 24+ hours ago (allows metrics to mature)
- Handles API rate limits with retry logic
- Marks processed posts to prevent duplicate collection

### ✅ **Multi-Platform Support**
- Platform-specific API integration
- Normalized metrics storage format
- Error handling for unsupported platforms
- Extensible for new platform addition

### ✅ **Performance Analytics**
- Weekly aggregated reports
- Platform-by-platform breakdown
- Total engagement calculations
- Average performance metrics

### ✅ **Error Handling**
- Failed API calls logged for review
- Retry logic for temporary failures
- Graceful handling of missing post IDs
- Comprehensive error reporting

## Database Schema

### Performance Metrics Table
```sql
performance_metrics:
- id (UUID, Primary Key)
- content_id (UUID, FK to content)
- publishing_log_id (UUID, FK to publishing_logs)
- metric_type ('engagement', 'reach', 'conversion')
- metric_name ('likes', 'shares', 'comments', etc.)
- metric_value (DECIMAL)
- metric_unit ('count', 'percentage', 'rate')
- measurement_date (TIMESTAMP)
- platform (VARCHAR)
- source ('platform_api')
- additional_data (JSONB)
```

### Updated Publishing Logs
```sql
publishing_logs (updated):
+ metrics_collected (BOOLEAN DEFAULT false)
```

## Installation & Setup

### 1. Database Migration
```bash
# Apply the database migration
docker-compose exec postgres psql -U n8n_user -d automation -f /docker-entrypoint-initdb.d/02-add-metrics-collected.sql
```

### 2. Import Workflow
1. Access N8N web interface
2. Go to Workflows → Import from File
3. Upload `tk-performance-tracking.json`
4. Activate the workflow

### 3. Configure Credentials
Ensure these credentials are set up in N8N:
- `Automation_DB` (PostgreSQL)
- `Meta_API` (Instagram/Facebook)
- `Twitter_API` (Twitter API v2)
- `LinkedIn_API` (LinkedIn Marketing)
- `Slack_Webhook` (Team notifications)

### 4. Test Execution
```bash
# Test daily collection (manual trigger)
# In N8N: Execute workflow manually with "Daily Performance Collection Trigger"

# Test weekly reporting (manual trigger)  
# In N8N: Execute workflow manually with "Weekly Report Trigger"
```

## Configuration Options

### Cron Schedule Customization
```javascript
// Daily collection - current: 8:00 AM daily
"expression": "0 8 * * *"

// Weekly reports - current: 9:00 AM Mondays  
"expression": "0 9 * * 1"

// Custom examples:
"0 10 * * *"    // 10:00 AM daily
"0 9 * * 2"     // 9:00 AM Tuesdays
"0 18 * * 5"    // 6:00 PM Fridays
```

### Platform Selection
Update the platform filtering logic in "Prepare Platform Metrics Collection" node:
```javascript
// Add new platforms or modify existing ones
case 'tiktok':
  return {
    platform: 'tiktok',
    // Add TikTok API configuration
  };
```

### Metrics Collection Timing
```javascript
// Current: Collect metrics from posts 24+ hours old
"value": "{{ $now.minus({hours: 24}).toISO() }}"

// Options:
"{{ $now.minus({hours: 12}).toISO() }}"  // 12 hours
"{{ $now.minus({days: 2}).toISO() }}"    // 2 days
"{{ $now.minus({weeks: 1}).toISO() }}"   // 1 week
```

## Monitoring & Maintenance

### Health Checks
- Monitor N8N execution history for failed runs
- Check `/docs/metrics/` directory for CSV generation
- Verify Slack notifications are arriving
- Review database for metrics collection coverage

### Troubleshooting

#### Common Issues
1. **No metrics collected**
   - Verify API credentials are valid
   - Check platform post IDs are populated
   - Confirm API rate limits not exceeded

2. **Missing weekly reports**
   - Check cron trigger is active
   - Verify Slack webhook URL is correct
   - Ensure `/docs/metrics/` directory exists

3. **Database errors**
   - Confirm `metrics_collected` field exists
   - Check PostgreSQL connection
   - Verify table permissions

#### Log Analysis
```bash
# Check N8N workflow execution logs
docker-compose logs n8n | grep "Performance Tracking"

# Check database for recent metrics
docker-compose exec postgres psql -U n8n_user -d automation -c "
  SELECT platform, COUNT(*) as metrics_count, MAX(measurement_date) as latest
  FROM performance_metrics 
  GROUP BY platform 
  ORDER BY latest DESC;
"

# Check publishing logs processing status
docker-compose exec postgres psql -U n8n_user -d automation -c "
  SELECT platform, publish_status, metrics_collected, COUNT(*) as count
  FROM publishing_logs 
  GROUP BY platform, publish_status, metrics_collected
  ORDER BY platform;
"
```

## Performance Impact

### Resource Usage
- **Daily execution**: ~5-10 minutes for 50 posts
- **Weekly reports**: ~2-3 minutes processing
- **Database growth**: ~5-15 records per published post
- **API calls**: 1 call per platform per post

### Optimization Tips
1. Adjust batch size limit in query (currently 50)
2. Implement platform-specific collection delays
3. Archive old metrics data periodically
4. Use database partitioning for large datasets

## CSV Report Format

Weekly reports saved to `/docs/metrics/weekly-report-YYYY-MM-DD.csv`:

```csv
Date,Platform,Metric,Posts,Total,Average,Maximum
2025-01-27,instagram,likes,15,1250,83.33,245
2025-01-27,instagram,comments,15,89,5.93,18
2025-01-27,twitter,likes,12,892,74.33,156
2025-01-27,twitter,retweets,12,234,19.50,45
2025-01-27,linkedin,likes,8,456,57.00,98
```

## Slack Report Format

```
📊 **TK Weekly Performance Report** - 2025-01-27

**INSTAGRAM**
• Posts: 15
• likes: 1250 total (avg: 83, max: 245)
• comments: 89 total (avg: 6, max: 18)
• shares: 156 total (avg: 10, max: 28)

**TWITTER**
• Posts: 12
• likes: 892 total (avg: 74, max: 156)
• retweets: 234 total (avg: 20, max: 45)
• replies: 67 total (avg: 6, max: 15)

**WEEK SUMMARY**
• Total Posts: 27
• Total Engagement: 2688
• Avg Engagement per Post: 100

📈 Detailed metrics saved to /docs/metrics/weekly-report-2025-01-27.csv
```

## Future Enhancements

### Planned Features
1. **Real-time webhook collection** for instant metrics
2. **Trend analysis** and performance predictions  
3. **Content performance scoring** based on metrics
4. **Automated content optimization** recommendations
5. **Custom reporting periods** (monthly, quarterly)
6. **Performance alerts** for exceptional content

### Integration Opportunities
1. **Google Analytics** integration for web traffic metrics
2. **Email marketing** performance correlation
3. **CRM integration** for lead attribution
4. **Business intelligence** dashboard connections

---

## Support & Documentation

For technical support or workflow customization:
- Review N8N execution logs
- Check database schema documentation  
- Refer to platform API documentation
- Monitor Slack notifications for errors

**Last Updated**: January 27, 2025
**Workflow Version**: 1.0
**Compatible with**: N8N 1.0+, PostgreSQL 13+
