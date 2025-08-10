# 🚀 n8n Implementation Guide: Step-by-Step Setup with Visuals

## 📖 Overview

Purpose: Stand up the full TradKeep Brand Sequence Automation Platform in n8n with crystal-clear steps. Each step explains what to do, how to do it, and why it matters, with visuals to see the flow.

Audience: Technical operators and builders setting up or maintaining the n8n workflows.

---

## 📦 Prerequisites and Environment

### What you’ll need
- n8n running (cloud or self-hosted)
- PostgreSQL database (credentials ready)
- Slack workspace and a bot or incoming webhook
- API credentials you plan to use: OpenAI, Twitter/X, LinkedIn, Instagram/Facebook (Meta), etc.
- Access to your Git repo with this directory

**Why**: Ensures all integrations can be configured without blockers.

### Windows notes
- You’re running PowerShell on Windows. Use the provided paths and examples as-is.
- If you use Docker for n8n/Postgres locally, ensure Docker Desktop is installed.

### Optional local install (Windows)
- Docker: Install Docker Desktop
- n8n via Docker (example):
  - `docker run -it --rm -p 5678:5678 -e N8N_HOST=localhost -e N8N_PORT=5678 -e N8N_PROTOCOL=http n8nio/n8n`
- Postgres via Docker (example):
  - `docker run --name tk-postgres -e POSTGRES_PASSWORD={{POSTGRES_PASSWORD}} -p 5432:5432 -d postgres:15`

---

## 🧩 High-Level Architecture Visual

**Why**: Provides mental model of how workflows interact.

Figure 1 — Architecture Overview

<div align="center">
  <img src="diagrams/architecture_simple.png" alt="Architecture Overview" style="max-width: 100%; border: 1px solid #e5e7eb; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);" />
  <br/>
  <sub style="color:#6b7280">System components and workflow interactions at a glance</sub>
</div>

---

## 🗃️ Database Preparation

### What
Ensure all tables exist and required columns are present.

### Why
Workflows write to and read from these tables. Missing schema causes failures.

### Actions
- Apply migrations in your repo (SQL files you created earlier for logs, error handling, metrics_collected flag, etc.).
- Minimum required tables include (conceptually):
  - requests (captures inbound content requests)
  - contents (generated content records)
  - approvals (approval status, approver, timestamps)
  - publishing_logs (per-platform published records, with metrics_collected boolean)
  - performance_metrics (normalized metrics per post/platform)
  - logs, error_config, notifications (for error monitoring & alerting)

💡 Tip: Create a read-only SQL user for BI/reporting later.

---

## 🔧 n8n Global Setup

### What
Configure credentials and environment variables in n8n.

### Why
Centralizes secrets and reduces node-level duplication.

### Actions in n8n
- Add Credentials
  - OpenAI API: API Key
  - Slack: Bot token or Incoming Webhook URL
  - Twitter/X API: OAuth2 or Bearer
  - LinkedIn API: OAuth2
  - Meta Graph (Instagram/Facebook): Page/IG token
  - PostgreSQL: Connection to your DB
- Create environment variables (n8n Settings > Environment)
  - APP_ENV, LOG_LEVEL, RETRY_DEFAULTS, SLACK_ALERT_CHANNEL_ID, etc.

🔐 Security: Store all secrets inside n8n credentials, not in node plain text.

---

## 📥 Import Base Workflows

### What
Bring in your prepared JSON workflows.

### Why
Establish the baseline to wire together the end-to-end flow.

### Files
- tk-brand-content-sequence-generator.json (content request API workflow)
- tk-brand-full-workflow.json (complete pipeline reference)
- Workflow #2: Validation & Human Approval (HTTP-triggered)
- Workflow #3: Publishing Scheduler & Publisher
- Workflow #4: Performance Tracking & Weekly Reporting

### Actions
- In n8n, click Import and upload each JSON.
- Confirm node credentials bindings (DB, HTTP requests, Slack, OpenAI) after import.

---

## 🧠 Content Request Workflow: Replace Placeholder with Real Pipeline

### What
Transform starter workflow into the full content generation pipeline.

### Why
Enables topic analysis, prompt building, content generation, validation, and response handling.

### Actions
- Open tk-brand-content-sequence-generator workflow.
- Replace the placeholder “Prepare Response” code node with the real sequence from tk-brand-full-workflow:
  - Topic Analysis → Prompt Builder → OpenAI Generation → TK Brand Validator
  - IF node to branch on approval score
  - Formatter (approved path) or Revision Feedback (needs-revision path)
- Immediately after the Webhook Trigger, add DB Create node:
  - Insert into requests: status = 'generated', payload metadata
  - Return request_id and store in workflowData for downstream nodes
- Ensure outputs map request_id to validation and publishing references.

### What each node does & why
- Topic Analysis: Classifies topic to brand pillar; aligns content to brand strategy.
- Prompt Builder: Generates structured system + content prompt for GPT; ensures consistency.
- OpenAI Generation: Produces draft content per contentType/platform.
- TK Brand Validator: Scores content quality, voice, clarity; blocks low-quality outputs.
- IF Branching: Routes approved items forward; returns helpful revision guidance otherwise.
- Formatter: Tailors content to each platform requirements and tone.
- DB Create: Creates traceable request record for analytics/auditability.

Figure 2 — Content Request Workflow

<div align="center">
  <img src="diagrams/content_workflow_simple.png" alt="Content Request Workflow" style="max-width: 100%; border: 1px solid #e5e7eb; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);" />
  <br/>
  <sub style="color:#6b7280">From webhook intake to validation and formatting paths</sub>
</div>

---

## ✅ Validation & Human Approval Workflow (Workflow #2)

### What
Independent workflow to handle auto-approvals and human approvals with Slack buttons.

### Why
Separates concerns; allows asynchronous approval and regeneration.

### Actions
- Ensure this workflow exposes an HTTP endpoint for the content workflow to call.
- Nodes:
  - HTTP Trigger (receives validation result + request_id + content)
  - Decision: auto-approval threshold?
  - DB Inserts: contents and approvals records
  - Slack Message: buttons (Approve Anyway, Regenerate)
  - Respond with status: approved or pending
- Separate Slack Button Handler workflow listens for interactive callbacks:
  - Approve: Updates approvals + contents; marks as final
  - Regenerate: Stores feedback; calls back original content generator webhook with context

Figure 3 — Validation & Approval Workflow

<div align="center">
  <img src="diagrams/validation_approval_simple.png" alt="Validation & Approval Workflow" style="max-width: 100%; border: 1px solid #e5e7eb; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);" />
  <br/>
  <sub style="color:#6b7280">Automated scoring with Slack-based human review loop</sub>
</div>

---

## 🚀 Publishing Scheduler & Publisher (Workflow #3)

### What
Picks approved content, formats per platform, schedules and publishes, logs results.

### Why
Operationalizes distribution to social platforms and keeps durable logs.

### Actions
- Cron or Polling Trigger to find contents where approval is final and not yet published.
- For each content:
  - Format: per platform rules (length, hashtags, line breaks, media references)
  - Schedule time: best-time logic (or immediate)
  - Publish: HTTP nodes for platform APIs (placeholders until real keys available)
  - DB: Insert into publishing_logs with platform_post_id, timestamps, errors (if any)

Figure 4 — Publishing Workflow

<div align="center">
  <img src="diagrams/publishing_simple.png" alt="Publishing Workflow" style="max-width: 100%; border: 1px solid #e5e7eb; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);" />
  <br/>
  <sub style="color:#6b7280">Scheduling, platform API publishing, and durable logs</sub>
</div>

---

## 📈 Performance Tracking & Reporting (Workflow #4)

### What
Collects engagement metrics 24+ hours after publish, stores metrics, posts weekly reports.

### Why
Enables performance insight, iteration, and ROI tracking.

### Actions
- Daily Cron: Query publishing_logs where metrics_collected=false and published_at > 24h.
- Fetch metrics per platform via API; normalize and insert into performance_metrics.
- Mark publishing_logs.metrics_collected=true.
- Weekly Cron (Mon 9 AM): Aggregate metrics and post Slack summary; save CSV to docs/metrics.

Figure 5 — Performance Tracking & Reporting

<div align="center">
  <img src="diagrams/metrics_reporting_simple.png" alt="Performance Tracking & Reporting" style="max-width: 100%; border: 1px solid #e5e7eb; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);" />
  <br/>
  <sub style="color:#6b7280">Daily metric collection and weekly cross-platform reporting</sub>
</div>

---

## 🧯 Error Handling, Logging, and Alerts

### What
Unified error logging and alerting framework across workflows.

### Why
Faster diagnosis, reliable retries, and proactive notifications.

### Actions
- Ensure logs, error_config, notifications tables exist.
- In n8n nodes:
  - Wrap critical HTTP/DB/OpenAI nodes with try/catch or IF-on-error paths.
  - On error, insert logs with context (workflow, node, payload, error).
  - Check error_config for retry strategy and notification rules.
  - Send Slack alerts for critical paths (e.g., publishing/DB failures).
- Optional Sentry: Add HTTP Request to send error events.

**Visual**
```mermaid
flowchart LR
  N[Node Exec] -->|Error| EH[Error Handler]
  EH --> LG[DB: logs]
  EH --> EC[DB: error_config]
  EC --> RT[Retry/Backoff]
  EH --> NT[DB: notifications]
  NT --> SL[Slack Alert]
```

---

## 📋 Configuration Checklists

### Global
- [ ] All credentials added in n8n (OpenAI, Slack, DB, platform APIs)
- [ ] Environment variables defined (channels, thresholds, feature flags)
- [ ] Webhook URLs exposed if self-hosted (HTTPS recommended)

### Content Workflow
- [ ] Webhook Trigger enabled and reachable
- [ ] DB Create node immediately after webhook
- [ ] Topic Analysis → Prompt Builder → OpenAI → Validator wired
- [ ] IF branches to formatter or revision feedback
- [ ] Respond nodes return proper JSON including request_id

### Validation & Approval
- [ ] HTTP Trigger endpoint configured
- [ ] Auto-approval thresholds set
- [ ] Slack buttons wired to callback handler
- [ ] DB inserts for contents and approvals verified

### Publishing
- [ ] Cron schedule set
- [ ] DB query selects only approved & unpublished
- [ ] Platform credentials saved and nodes authorized
- [ ] publishing_logs populated with platform_post_id

### Metrics & Reporting
- [ ] Daily cron set
- [ ] metrics_collected flag updated after insert
- [ ] Weekly cron set to 09:00 Monday
- [ ] Slack summary channel configured
- [ ] CSV folder path exists (docs/metrics)

### Error Handling
- [ ] logs, error_config, notifications present
- [ ] Critical nodes wrapped with error paths
- [ ] Slack alerts on critical errors tested

---

## 🔬 Testing & Verification

### What
Validate flows before production.

### Why
Prevents bad data, broken posts, and noisy alerts.

### Actions
- Unit tests: Topic Analysis mappings and Validator thresholds (see tests/)
- E2E test: POST to content webhook with sample payload
- Dry-run: Use platform sandboxes or test pages where possible
- DB sanity checks: Verify inserts in requests, contents, approvals, publishing_logs
- Slack: Validate interactive buttons and responses

#### Sample test payload
```
{
  "topic": "revenge trading",
  "contentType": "deep-educational",
  "platform": "instagram",
  "audience": "beginner retail traders"
}
```

---

## 🚢 Deployment and Operations

### What
Promote to production and maintain reliability.

### Why
Stable operations with observability and security.

### Actions
- Production n8n: HTTPS, auth configured, backups enabled
- DB: Automated backups, PITR where appropriate
- Secrets rotation: Quarterly or per policy
- Monitoring: Slack alerts on failures; weekly success summaries
- Versioning: Export workflow JSON on change; tag releases in Git

---

## 🧭 Quick Troubleshooting Map

- Webhook 404/timeout → Check endpoint exposure and credentials
- OpenAI errors → Check API key, model name, rate limits
- DB failures → Verify connection, SSL, schema/migrations
- Slack button no-op → Confirm interactivity URL and permissions
- Publishing failure → Re-auth platform, inspect API response; respect rate limits
- Metrics empty → Validate platform_post_id saved and >24h wait logic

---

## 📎 Appendices

### Appendix A: Node-Level Tips
- Use paired Set nodes to carry request_id throughout
- Guardrails: Add length checks for captions/tweets
- Use Wait or manual schedule for time-of-day posting windows
- Prefix Slack alerts with workflow name and node id
- Store last-run timestamps for idempotent pollers

### Appendix B: Data Contracts
- Content request payload: topic, contentType, platform, audience, optional revisionContext
- Validation response to Workflow #2: request_id, content_draft, scores, decision
- Publishing log: request_id, content_id, platform, platform_post_id, published_at, error
- Performance metrics: platform, platform_post_id, likes, comments, shares, impressions, etc.

### Appendix C: Visual Index
- Architecture: How workflows compose end-to-end
- Content Workflow: From webhook to validation feedback
- Validation & Approval: HTTP + Slack interactive loop
- Publishing: Scheduler → API → Logs
- Metrics: Daily/Weekly cycles and outputs
