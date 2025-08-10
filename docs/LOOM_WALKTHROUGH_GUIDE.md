# 🎥 Loom Walkthrough Recording Guide

## 📹 Overview

This guide provides templates and scripts for creating 3-minute Loom walkthrough videos for each workflow in the TradKeep Brand Sequence Automation Platform. Each video should be concise, focused, and provide clear value to team members.

---

## 🎯 Recording Objectives

### Primary Goals
- **Clarity**: Explain workflow purpose and functionality
- **Efficiency**: Cover key points in under 3 minutes
- **Actionability**: Viewers can implement/use the workflow after watching
- **Consistency**: Standardized format across all workflows

### Target Audience
- **Content Team**: Understanding content generation and approval processes
- **Marketing Team**: Social media publishing and performance tracking
- **Technical Team**: Infrastructure management and troubleshooting
- **Management**: High-level overview and business impact

---

## 🎬 Recording Setup

### Technical Requirements
- **Recording Tool**: Loom (loom.com)
- **Screen Resolution**: 1920x1080 (Full HD)
- **Audio**: Clear microphone, quiet environment
- **Browser**: Chrome/Edge with N8N interface open
- **Preparation**: Test workflows beforehand

### Pre-Recording Checklist
- [ ] N8N workflows tested and functional
- [ ] Sample data prepared for demonstrations
- [ ] Recording script reviewed
- [ ] Environment noise minimized
- [ ] Screen sharing permissions granted
- [ ] Loom account configured

---

## 🎙️ Workflow-Specific Recording Scripts

### Workflow 1: Content Generator

**Duration**: 3 minutes  
**Focus**: AI-powered brand content creation

```
Script Template:

"Hi, this is [Your Name]. In the next 3 minutes, I'll walk you through our Content Generator workflow - the brain of our TradKeep automation system.

[0:00-0:30] OVERVIEW
This workflow takes a simple content request and transforms it into brand-consistent TradKeep content using AI. Let me show you how it works.

[0:30-1:00] INPUT DEMONSTRATION
I'll trigger it with a webhook call. Here's a typical request: topic 'Psychology over strategy', content type 'deep-educational', platform 'Instagram'. Watch how it processes this.

[1:00-2:00] WORKFLOW WALKTHROUGH
First, it analyzes the topic and maps it to our brand pillars - in this case 'Psychology Over Strategy'. Next, it builds a TradKeep-specific prompt with our tough-love coaching voice. Then GPT-4 generates the content.

[2:00-2:30] BRAND VALIDATION
Here's the magic - our brand validator scores the content against 4 criteria: voice consistency, psychology focus, contrarian approach, and systems language. Only scores above 8 pass automatically.

[2:30-3:00] RESULTS & NEXT STEPS  
The output includes generated content, validation scores, and formatted versions for each platform. If approved, it automatically triggers our publishing workflow. Questions? Check our documentation or Slack #automation-support."

Recording Notes:
- Show actual webhook request in browser
- Navigate through N8N workflow nodes
- Highlight brand validation scoring
- Display sample generated content
```

### Workflow 2: Validation & Approval

**Duration**: 3 minutes  
**Focus**: Quality control and approval process

```
Script Template:

"Welcome to the Validation & Approval workflow walkthrough. This is our quality gate that ensures every piece of content meets TradKeep standards.

[0:00-0:30] WORKFLOW PURPOSE
This workflow receives content from our generator, validates it against brand criteria, and manages the human approval process. It's our quality control center.

[0:30-1:00] VALIDATION PROCESS
Content comes in and gets scored on four dimensions: voice consistency, psychology focus, contrarian elements, and systems language. Each gets a score of 1-10.

[1:00-1:30] APPROVAL ROUTING
Score 8 or above? Auto-approved and sent to publishing. Score 6-7? Goes to manual review via email. Below 6? Back to content generation with feedback.

[1:30-2:00] EMAIL APPROVAL DEMO
Let me show you the approval email. It includes the content, scores, and simple approve/reject buttons. Approvers can add feedback for improvements.

[2:00-2:30] DATABASE TRACKING
All decisions are logged in our database with approval status, feedback, and timestamps. We track everything for analytics and continuous improvement.

[2:30-3:00] INTEGRATION
Once approved, content automatically flows to our publishing workflow. Rejected content gets feedback and triggers regeneration. This ensures only quality content reaches our audience."

Recording Notes:
- Show validation scoring in detail
- Display sample approval email
- Demonstrate database logging
- Show workflow connections
```

### Workflow 3: Platform Publishing

**Duration**: 3 minutes  
**Focus**: Multi-platform content distribution

```
Script Template:

"This is the Publishing workflow - where our approved content gets formatted and distributed across all our social platforms.

[0:00-0:30] MULTI-PLATFORM APPROACH
This workflow takes approved content and formats it specifically for Instagram, Twitter, LinkedIn, and future platforms. Each platform has unique requirements.

[0:30-1:00] CONTENT FORMATTING
Watch how it transforms content. For Instagram: carousel slides with branded templates. For Twitter: threaded posts under 280 characters. LinkedIn: professional formatting with business hashtags.

[1:00-1:30] SCHEDULING & OPTIMIZATION
Content is scheduled for optimal times per platform. Instagram at 9 AM and 5 PM, Twitter during lunch and evening, LinkedIn on business days. We maximize visibility.

[1:30-2:00] API INTEGRATION
The workflow connects to each platform's API. Twitter API v2, LinkedIn Marketing API, Instagram Graph API. All authenticated and rate-limited properly.

[2:00-2:30] ERROR HANDLING
If a platform fails, the workflow retries automatically. Rate limits? It waits and retries. Authentication issues? Alerts the team immediately via Slack.

[2:30-3:00] TRACKING & ANALYTICS
Every published post is logged with platform URLs, post IDs, and metadata. This feeds into our performance tracking for continuous improvement analysis."

Recording Notes:
- Show formatted content for each platform
- Display scheduling configuration
- Demonstrate error handling
- Show published posts live
```

### Workflow 4: Performance Tracking

**Duration**: 3 minutes  
**Focus**: Analytics and engagement monitoring

```
Script Template:

"Welcome to our Performance Tracking workflow - the analytics engine that measures content success across all platforms.

[0:00-0:30] ANALYTICS OVERVIEW
This workflow runs daily to collect engagement metrics from every platform where we publish. It feeds our continuous improvement system with data.

[0:30-1:00] DATA COLLECTION
It pulls likes, comments, shares, saves from Instagram. Retweets, replies, clicks from Twitter. Reactions, shares, views from LinkedIn. All via official APIs.

[1:00-1:30] DATABASE STORAGE
All metrics are stored in our performance_metrics table with timestamps, allowing us to track trends over time. We can see which content types perform best when.

[1:30-2:00] ANALYSIS FEATURES
The system calculates engagement rates, reach metrics, and conversion data. It identifies top and bottom 10% performers for our weekly analysis.

[2:00-2:30] AUTOMATED REPORTING
Performance data feeds into our continuous improvement workflow, which generates weekly insights reports for the team via email and Slack.

[2:30-3:00] BUSINESS VALUE
This data helps us double down on what works and eliminate what doesn't. We've improved engagement rates by 30% using these insights. It's data-driven content strategy in action."

Recording Notes:
- Show metrics collection in progress
- Display database performance data
- Demonstrate analytics dashboards
- Show sample performance reports
```

### Workflow 5: Continuous Improvement

**Duration**: 3 minutes  
**Focus**: AI-driven weekly performance analysis

```
Script Template:

"This is our Continuous Improvement workflow - the AI analyst that makes our content better every week.

[0:00-0:30] AI-POWERED INSIGHTS
Every Sunday, this workflow analyzes the past week's content performance and generates insights using GPT-4. It's like having a data scientist working 24/7.

[0:30-1:00] TOP/BOTTOM ANALYSIS
It identifies the top and bottom 10% performing content by engagement rate, then analyzes what made the difference. Language patterns, topics, format, timing.

[1:00-1:30] PATTERN RECOGNITION
The AI looks for successful language patterns in high performers vs unsuccessful ones in low performers. It discovers what resonates with our TradKeep audience.

[1:30-2:00] ACTIONABLE RECOMMENDATIONS
Instead of just data, it provides specific recommendations: 'Use more contrarian statements', 'Focus on internal systems language', 'Post Instagram carousels at 5 PM'.

[2:00-2:30] AUTOMATED REPORTING
Results are emailed to the content team, marketing team, and stakeholders. Clean HTML reports with visuals and JSON data for deeper analysis.

[2:30-3:00] CONTINUOUS EVOLUTION
These insights feed back into our content generation prompts, making each week's content better than the last. It's a self-improving system that gets smarter over time."

Recording Notes:
- Show AI analysis in progress
- Display sample insights report
- Demonstrate recommendation implementation
- Show improvement metrics over time
```

---

## 📊 Recording Templates by Audience

### For Content Team

**Focus**: Content creation and approval processes

```
Content Team Recording Checklist:
□ Show how to make content requests
□ Explain brand validation criteria  
□ Demonstrate approval email process
□ Show where to find published content
□ Explain performance feedback loop
```

### For Marketing Team

**Focus**: Platform publishing and performance

```
Marketing Team Recording Checklist:
□ Show multi-platform publishing
□ Demonstrate scheduling optimization
□ Explain performance metrics collection
□ Show weekly insights reports
□ Display engagement analytics
```

### For Technical Team

**Focus**: Infrastructure and troubleshooting

```
Technical Team Recording Checklist:
□ Show workflow monitoring
□ Demonstrate error handling
□ Explain database schema
□ Show API integration status
□ Display system health metrics
```

### For Management

**Focus**: Business value and ROI

```
Management Recording Checklist:
□ Explain business impact
□ Show efficiency improvements
□ Demonstrate ROI metrics
□ Highlight success stories
□ Present scalability benefits
```

---

## 🎨 Recording Best Practices

### Visual Guidelines
- **Cursor Movement**: Smooth, purposeful cursor movements
- **Highlighting**: Use browser inspect or annotations to highlight key elements
- **Zoom**: Zoom into important areas for clarity
- **Transitions**: Smooth transitions between workflow steps

### Audio Guidelines
- **Pace**: Speak clearly at moderate pace
- **Enthusiasm**: Maintain engaging, professional tone
- **Clarity**: Avoid filler words (um, uh, you know)
- **Volume**: Consistent audio levels throughout

### Content Guidelines
- **Structure**: Follow intro → demo → key points → conclusion
- **Time Management**: Allocate time per section strictly
- **Value Focus**: Emphasize business value and user benefits
- **Call to Action**: End with clear next steps

---

## 📋 Post-Recording Checklist

### Video Quality Review
- [ ] Audio quality clear throughout
- [ ] Screen content visible and readable
- [ ] No sensitive information displayed
- [ ] All workflow steps demonstrated
- [ ] Recording duration under 3 minutes

### Content Review
- [ ] Key learning objectives covered
- [ ] Accurate technical information
- [ ] Clear value proposition explained
- [ ] Appropriate for target audience
- [ ] Professional presentation quality

### Publishing Steps
- [ ] Upload to Loom with descriptive title
- [ ] Add detailed description with key points
- [ ] Set appropriate privacy settings
- [ ] Add to internal video library
- [ ] Share links with relevant teams

---

## 📚 Video Library Organization

### Naming Convention
```
Format: "TK-Automation-[WorkflowName]-[Audience]-[Version]"

Examples:
- TK-Automation-ContentGenerator-ContentTeam-v1.0
- TK-Automation-Publishing-MarketingTeam-v1.0
- TK-Automation-Overview-Management-v1.0
```

### Storage Structure
```
📁 TradKeep Automation Walkthroughs/
├── 📁 Workflow Specific/
│   ├── 📹 01-Content-Generator-3min.mp4
│   ├── 📹 02-Validation-Approval-3min.mp4
│   ├── 📹 03-Platform-Publishing-3min.mp4
│   ├── 📹 04-Performance-Tracking-3min.mp4
│   └── 📹 05-Continuous-Improvement-3min.mp4
├── 📁 Audience Specific/
│   ├── 📹 Content-Team-Overview-3min.mp4
│   ├── 📹 Marketing-Team-Overview-3min.mp4
│   ├── 📹 Technical-Team-Overview-3min.mp4
│   └── 📹 Management-Overview-3min.mp4
└── 📁 Getting Started/
    ├── 📹 Platform-Overview-3min.mp4
    ├── 📹 First-Time-Setup-3min.mp4
    └── 📹 Quick-Start-Guide-3min.mp4
```

### Video Descriptions Template
```
## TradKeep Automation: [Workflow Name] Walkthrough

**Duration**: 3 minutes  
**Audience**: [Target Audience]  
**Updated**: [Date]

### What You'll Learn:
- [Key Point 1]
- [Key Point 2]  
- [Key Point 3]

### Prerequisites:
- Access to N8N interface
- [Any specific requirements]

### Related Resources:
- 📖 [Link to documentation]
- 💬 Questions? Ask in #automation-support
- 🎥 [Links to related videos]

### Next Steps:
- [Actionable next step 1]
- [Actionable next step 2]
```

---

## 🔄 Maintenance Schedule

### Regular Updates
- **Monthly**: Review video analytics and feedback
- **Quarterly**: Update recordings for major workflow changes
- **Annually**: Complete refresh of all walkthrough content

### Version Control
```
Version Naming: v[Major].[Minor]

Examples:
v1.0 - Initial recording
v1.1 - Minor updates/corrections
v2.0 - Major workflow changes
```

### Update Triggers
- Significant workflow modifications
- New platform integrations
- User interface changes
- Team feedback requiring clarification
- Performance improvements

---

## 📞 Support & Feedback

### Getting Help
- **Technical Issues**: Contact dev team via #automation-support
- **Content Questions**: Reach out to content team lead
- **Recording Setup**: IT support for Loom configuration

### Feedback Collection
- **Post-Video Survey**: Send to all viewers after 1 week
- **Team Feedback Sessions**: Monthly review meetings
- **Usage Analytics**: Track view counts and completion rates

### Improvement Process
1. **Collect**: Gather feedback and analytics
2. **Analyze**: Identify improvement opportunities  
3. **Plan**: Schedule updates and new recordings
4. **Execute**: Record and publish improvements
5. **Measure**: Track impact of changes

---

## 🎯 Success Metrics

### Engagement Metrics
- **View Completion Rate**: Target >80%
- **Team Feedback Score**: Target >4.0/5.0
- **Knowledge Retention**: Post-video quiz scores >80%

### Business Impact
- **Onboarding Time**: Reduction in new team member ramp-up
- **Support Tickets**: Decrease in workflow-related questions
- **Adoption Rate**: Increase in workflow usage across teams

### Quality Indicators
- **Technical Accuracy**: Zero factual errors reported
- **Clarity Score**: User feedback >4.0/5.0 for clarity
- **Update Frequency**: Maintain current content within 30 days

---

**Document Owner**: Content & Training Team  
**Last Updated**: 08/09/2025 
**Next Review**: October 2025