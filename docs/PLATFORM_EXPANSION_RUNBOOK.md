# Platform Expansion Runbook

## 📖 Overview

This runbook provides step-by-step instructions for adding new social media platforms or content types to the TradKeep Brand Sequence Automation Platform. It ensures consistent implementation and maintains system integrity when expanding capabilities.

---

## 🆕 Adding New Social Media Platforms

### Prerequisites Checklist

- [ ] Platform API documentation reviewed
- [ ] API credentials/tokens obtained
- [ ] Rate limits and quotas understood
- [ ] Content formatting requirements documented
- [ ] Test account available

### Step 1: API Integration Setup

#### 1.1 Research Platform API
```bash
# Document the following:
- API endpoint URLs
- Authentication method (OAuth2, API Key, etc.)
- Required scopes/permissions
- Rate limits and quotas
- Content format requirements
- Media upload capabilities
- Scheduling features
```

#### 1.2 Create API Credentials in N8N
1. Navigate to **N8N Settings > Credentials**
2. Click **Add Credential**
3. Search for platform-specific node or use **HTTP Request Auth**
4. Configure authentication:

**For OAuth2 platforms:**
```
Name: [Platform]_API
Type: OAuth2 API
Client ID: your_client_id
Client Secret: your_client_secret
Auth URL: platform_auth_endpoint
Token URL: platform_token_endpoint
Scope: required_permissions
```

**For API Key platforms:**
```
Name: [Platform]_API
Type: Header Auth
Header: Authorization
Value: Bearer YOUR_API_KEY
```

### Step 2: Database Schema Updates

#### 2.1 Add Platform to Database
```sql
-- Update publishing_logs table for new platform
ALTER TABLE publishing_logs 
ADD CONSTRAINT check_platform 
CHECK (platform IN ('twitter', 'linkedin', 'instagram', 'facebook', 'tiktok', 'youtube', 'your_new_platform'));

-- Add platform-specific configuration if needed
INSERT INTO platform_configs (platform_name, config_data) VALUES (
  'your_new_platform',
  '{
    "max_text_length": 280,
    "supports_images": true,
    "supports_videos": true,
    "optimal_times": ["09:00", "12:00", "17:00"],
    "hashtag_limit": 30,
    "scheduling_advance_days": 30
  }'::jsonb
);
```

#### 2.2 Update Performance Metrics
```sql
-- Add platform-specific metrics
INSERT INTO metric_definitions (platform, metric_name, metric_type, description) VALUES 
('your_new_platform', 'likes', 'engagement', 'Number of likes on posts'),
('your_new_platform', 'shares', 'engagement', 'Number of shares/reposts'),
('your_new_platform', 'views', 'reach', 'Number of post views'),
('your_new_platform', 'clicks', 'conversion', 'Number of link clicks');
```

### Step 3: Content Formatting Implementation

#### 3.1 Update Content Formatter
Edit `workflows/production/tk-formatting-scheduling.json` and add platform formatting:

```javascript
// Add to formatForPlatform function
function formatForNewPlatform(content, topic) {
  return {
    platform: 'your_new_platform',
    format: 'post', // or 'video', 'story', etc.
    content: {
      text: truncateText(content, 280), // Platform text limit
      hashtags: generateHashtags(topic),
      media_requirements: {
        image_size: '1080x1080',
        video_duration_max: 60,
        supported_formats: ['jpg', 'png', 'mp4']
      }
    },
    scheduling: {
      optimal_times: ['09:00', '12:00', '17:00'],
      timezone: 'UTC'
    }
  };
}

// Add case to switch statement
switch (platform.toLowerCase()) {
  // ... existing cases
  case 'your_new_platform':
    formattedContent = formatForNewPlatform(content, topic);
    break;
  default:
    formattedContent = formatForInstagram(content, topic);
}
```

#### 3.2 Create Platform-Specific Validation
```javascript
// Add to brand validator
const platformValidation = {
  'your_new_platform': {
    maxLength: 280,
    requiredElements: ['hashtags'],
    forbiddenContent: ['external_links'],
    imageRequirements: {
      minWidth: 400,
      maxWidth: 1080,
      aspectRatio: '1:1'
    }
  }
};
```

### Step 4: Publishing Workflow Integration

#### 4.1 Create Publishing Node
1. Open `tk-formatting-scheduling.json` workflow
2. Add new HTTP Request node for platform:

```json
{
  "parameters": {
    "url": "https://api.newplatform.com/v1/posts",
    "authentication": "predefinedCredentialType",
    "nodeCredentialType": "newPlatformApi",
    "sendHeaders": true,
    "headerParameters": {
      "parameters": [
        {
          "name": "Content-Type",
          "value": "application/json"
        }
      ]
    },
    "sendBody": true,
    "bodyContentType": "json",
    "jsonBody": "={{ $json.platformContent }}"
  },
  "name": "Publish to New Platform",
  "type": "n8n-nodes-base.httpRequest"
}
```

#### 4.2 Add Error Handling
```javascript
// Add platform-specific error handling
const platformErrors = {
  'your_new_platform': {
    'RATE_LIMIT_EXCEEDED': {
      retryAfter: 3600,
      retryable: true
    },
    'CONTENT_TOO_LONG': {
      retryable: false,
      action: 'truncate_content'
    },
    'INVALID_MEDIA': {
      retryable: false,
      action: 'regenerate_media'
    }
  }
};
```

### Step 5: Performance Tracking Setup

#### 5.1 Create Metrics Collection Node
```javascript
// Add to performance tracking workflow
async function collectPlatformMetrics(postId, platform) {
  const endpoints = {
    'your_new_platform': `https://api.newplatform.com/v1/posts/${postId}/insights`
  };
  
  const response = await httpRequest({
    url: endpoints[platform],
    method: 'GET',
    headers: {
      'Authorization': 'Bearer ' + credentials.accessToken
    }
  });
  
  return {
    likes: response.data.like_count,
    shares: response.data.share_count,
    views: response.data.view_count,
    engagement_rate: response.data.engagement_rate
  };
}
```

#### 5.2 Update Continuous Improvement Analysis
```javascript
// Add platform to analysis
const platformInsights = {
  'your_new_platform': {
    bestPostingTimes: ['09:00', '12:00', '17:00'],
    optimalContentLength: '150-200 chars',
    topPerformingContentTypes: ['educational', 'motivational'],
    hashtagRecommendations: ['#trading', '#psychology']
  }
};
```

### Step 6: Testing & Validation

#### 6.1 Create Test Content
```json
{
  "topic": "Test content for new platform",
  "contentType": "power-statements",
  "platform": "your_new_platform",
  "urgency": "normal"
}
```

#### 6.2 Test Workflow Execution
```bash
# Test content generation
curl -X POST https://your-n8n-instance/webhook/tk-content-request \
  -H "Content-Type: application/json" \
  -d '{"topic": "Test", "platform": "your_new_platform"}'

# Verify database entries
SELECT * FROM publishing_logs WHERE platform = 'your_new_platform';
SELECT * FROM performance_metrics WHERE platform = 'your_new_platform';
```

#### 6.3 Monitor Error Logs
```sql
-- Check for platform-specific errors
SELECT * FROM logs 
WHERE log_type = 'platform_error' 
  AND additional_data->>'platform' = 'your_new_platform'
ORDER BY created_at DESC;
```

---

## 📝 Adding New Content Types

### Step 1: Define Content Type Specifications

#### 1.1 Content Type Analysis
Document the following:
- **Purpose**: What goal does this content type serve?
- **Format**: Text, image, video, carousel, etc.
- **Length**: Character/word count ranges
- **Structure**: Required elements and format
- **Platforms**: Which platforms support this type
- **Brand Alignment**: How it fits TK brand pillars

#### 1.2 Create Content Type Definition
```javascript
const newContentType = {
  name: 'trading_case_study',
  description: 'Real trading scenario analysis with psychological insights',
  format: 'multi_slide',
  specifications: {
    slides: {
      min: 3,
      max: 7
    },
    wordCount: {
      perSlide: {min: 50, max: 150},
      total: {min: 200, max: 800}
    },
    requiredElements: [
      'scenario_setup',
      'psychological_challenge', 
      'tk_solution',
      'key_takeaway'
    ],
    brandPillars: ['Psychology Over Strategy', 'Internal Operating System']
  }
};
```

### Step 2: Update Content Generation Prompts

#### 2.1 Add to Prompt Builder
Edit the prompt builder in `tk-brand-content-generator-v2.json`:

```javascript
const contentTypePrompts = {
  // ... existing prompts
  'trading_case_study': `Create a trading case study that illustrates psychological challenges traders face and how TK principles provide solutions.

STRUCTURE REQUIREMENTS:
- Slide 1: Scenario Setup - Describe a relatable trading situation
- Slide 2-3: Psychological Challenge - Identify the internal obstacles
- Slide 4-5: TK Solution - Apply TK principles and systems thinking
- Slide 6: Key Takeaway - Memorable lesson aligned with TK brand

FORMAT: Multi-slide breakdown with clear, actionable insights
TONE: Coaching and educational, not preachy
FOCUS: Internal systems and psychology over technical analysis

Each slide should be 50-150 words with practical application.`
};
```

#### 2.2 Update Content Type Validation
```javascript
const contentTypeValidation = {
  // ... existing validation
  'trading_case_study': {
    requiredSections: ['scenario', 'challenge', 'solution', 'takeaway'],
    slideCount: {min: 4, max: 7},
    wordCountPerSlide: {min: 50, max: 150},
    brandAlignment: {
      psychologyFocus: true,
      contrarian: true,
      systemsLanguage: true
    }
  }
};
```

### Step 3: Update Brand Validation Scoring

#### 3.1 Add Content Type Specific Scoring
```javascript
function scoreContentType(content, contentType) {
  const typeSpecificScoring = {
    'trading_case_study': {
      scenarioRealism: checkRealisticScenario(content),
      psychologicalDepth: checkPsychologicalInsights(content),
      solutionClarity: checkSolutionApplication(content),
      takeawayMemorability: checkTakeawayStrength(content)
    }
  };
  
  return typeSpecificScoring[contentType] || defaultScoring(content);
}
```

#### 3.2 Update Validation Criteria
```javascript
const validationCriteria = {
  // ... existing criteria
  'trading_case_study': {
    minScore: 7, // Higher bar for case studies
    requiredElements: {
      realistic_scenario: true,
      psychological_insight: true,
      tk_solution: true,
      actionable_takeaway: true
    },
    brandPillarAlignment: ['Psychology Over Strategy', 'Internal Operating System']
  }
};
```

### Step 4: Platform Formatting Updates

#### 4.1 Add Platform-Specific Formatting
```javascript
function formatCaseStudyForPlatform(caseStudy, platform) {
  const platformFormats = {
    'instagram': {
      format: 'carousel',
      slides: caseStudy.slides.map((slide, index) => ({
        slideNumber: index + 1,
        content: slide.content,
        design: index === 0 ? 'scenario_template' : 'insight_template'
      })),
      caption: generateCaption(caseStudy),
      hashtags: ['#tradingpsychology', '#casestudy', '#tradekeep']
    },
    'linkedin': {
      format: 'long_post',
      content: formatLinkedInCaseStudy(caseStudy),
      hashtags: ['#Trading', '#Psychology', '#ProfessionalDevelopment']
    }
  };
  
  return platformFormats[platform];
}
```

### Step 5: Database Schema Updates

#### 5.1 Update Content Type Constraints
```sql
-- Add new content type to enum or check constraint
ALTER TABLE content 
DROP CONSTRAINT IF EXISTS check_content_type;

ALTER TABLE content 
ADD CONSTRAINT check_content_type 
CHECK (content_type IN (
  'blog_post', 
  'social_media', 
  'email', 
  'ad_copy', 
  'deep-educational',
  'pov-scenarios',
  'power-statements',
  'comparison-charts',
  'trading_case_study'
));
```

#### 5.2 Add Content Type Metrics
```sql
-- Track content type performance
CREATE TABLE content_type_performance (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  content_type VARCHAR NOT NULL,
  platform VARCHAR NOT NULL,
  avg_engagement_rate DECIMAL(5,4),
  avg_reach INTEGER,
  total_posts INTEGER,
  analysis_period_start TIMESTAMP,
  analysis_period_end TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Step 6: Continuous Improvement Integration

#### 6.1 Add to Weekly Analysis
```javascript
// Add content type to analysis
const contentTypeInsights = {
  'trading_case_study': {
    successFactors: [
      'realistic_scenarios',
      'clear_psychological_insights',
      'actionable_solutions'
    ],
    commonPitfalls: [
      'too_theoretical',
      'lacks_tk_voice',
      'unclear_takeaway'
    ],
    improvementAreas: [
      'scenario_selection',
      'solution_clarity',
      'brand_alignment'
    ]
  }
};
```

### Step 7: Testing & Validation

#### 7.1 Generate Test Content
```json
{
  "topic": "Revenge trading after a big loss",
  "contentType": "trading_case_study",
  "platform": "instagram",
  "urgency": "normal"
}
```

#### 7.2 Validate Output Quality
- ✅ Meets word count requirements
- ✅ Contains all required elements
- ✅ Maintains TK brand voice
- ✅ Provides actionable insights
- ✅ Scores 7+ on validation

---

## 📋 Platform-Specific Implementation Checklist

### Before Starting
- [ ] API documentation reviewed
- [ ] Test credentials obtained  
- [ ] Content requirements documented
- [ ] Team approvals received

### Implementation Phase
- [ ] Database schema updated
- [ ] N8N credentials configured
- [ ] Content formatting implemented
- [ ] Publishing workflow updated
- [ ] Error handling added
- [ ] Performance tracking configured

### Testing Phase
- [ ] Test content generated
- [ ] Publishing workflow tested
- [ ] Error scenarios validated
- [ ] Performance metrics collected
- [ ] Team feedback incorporated

### Deployment Phase
- [ ] Production credentials configured
- [ ] Monitoring alerts set up
- [ ] Documentation updated
- [ ] Team training completed
- [ ] Rollback plan prepared

---

## 🚨 Troubleshooting Common Issues

### API Integration Problems

**Issue**: Authentication failures
**Solution**: 
```bash
# Verify credentials in N8N
# Check API token expiration
# Validate required scopes/permissions
# Test with minimal API call
```

**Issue**: Rate limit exceeded
**Solution**:
```javascript
// Implement exponential backoff
const retryDelay = Math.min(1000 * Math.pow(2, attempt), 300000);
// Add rate limit handling to error handling node
```

### Content Formatting Issues

**Issue**: Content doesn't meet platform requirements
**Solution**:
```javascript
// Add strict validation
function validatePlatformContent(content, platform) {
  const requirements = platformRequirements[platform];
  
  if (content.length > requirements.maxLength) {
    throw new Error(`Content exceeds ${platform} limit`);
  }
  
  return true;
}
```

### Database Issues

**Issue**: Foreign key constraint violations
**Solution**:
```sql
-- Verify parent records exist
SELECT * FROM content WHERE id = 'parent-id';
-- Check constraint definitions
SELECT constraint_name, constraint_type 
FROM information_schema.table_constraints 
WHERE table_name = 'your_table';
```

---

## 📞 Support Resources

- **Technical Issues**: Development team via Slack #n8n-support
- **Content Questions**: Brand strategy team via email
- **Database Issues**: Analytics team via #data-platform
- **API Problems**: Check platform developer documentation
- **Emergency**: Contact platform admin immediately

---

## 📄 Documentation Templates

### Platform Integration Template
```markdown
# [Platform Name] Integration

## Overview
- **Platform**: [Name]
- **API Version**: [Version]
- **Authentication**: [Type]
- **Added Date**: [Date]

## Configuration
- **Credentials**: [Credential Name]
- **Rate Limits**: [Limits]
- **Content Format**: [Requirements]

## Testing
- **Test Account**: [Details]
- **Test Results**: [Pass/Fail]
- **Known Issues**: [List]
```

### Content Type Template  
```markdown
# [Content Type] Specification

## Overview
- **Type**: [Name]
- **Purpose**: [Description]
- **Brand Pillars**: [Alignment]

## Requirements
- **Format**: [Structure]
- **Length**: [Word count]
- **Elements**: [Required components]

## Validation
- **Minimum Score**: [Score]
- **Key Metrics**: [Metrics]
```

---

## 🔄 Version History

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0 | Jan 2025 | Initial runbook creation | Platform Team |

---

**Last Updated**: August 9th, 2025
**Next Review**: September 1st, 2025
