-- Create automation database tables
-- This script runs automatically when the PostgreSQL container starts for the first time

-- Enable UUID extension for generating unique identifiers
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Requests table: Store automation requests
CREATE TABLE IF NOT EXISTS requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_type VARCHAR(100) NOT NULL, -- 'content_generation', 'social_posting', 'approval_workflow', etc.
    status VARCHAR(50) NOT NULL DEFAULT 'pending', -- 'pending', 'processing', 'completed', 'failed', 'cancelled'
    priority INTEGER DEFAULT 5, -- 1-10 scale, 1 being highest priority
    requester_id VARCHAR(255),
    requester_email VARCHAR(255),
    request_data JSONB, -- Flexible JSON storage for request parameters
    workflow_id VARCHAR(255), -- N8N workflow ID that processed this request
    execution_id VARCHAR(255), -- N8N execution ID
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    error_message TEXT,
    tags VARCHAR(255)[] -- Array of tags for categorization
);

-- Content table: Store generated content and its metadata
CREATE TABLE IF NOT EXISTS content (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
    content_type VARCHAR(100) NOT NULL, -- 'blog_post', 'social_media', 'email', 'ad_copy', etc.
    title VARCHAR(500),
    content_text TEXT NOT NULL,
    content_html TEXT,
    metadata JSONB, -- Store additional metadata like keywords, tone, target audience, etc.
    ai_model_used VARCHAR(100), -- 'gpt-4', 'gpt-3.5-turbo', 'claude', etc.
    prompt_used TEXT, -- Store the prompt that generated this content
    word_count INTEGER,
    character_count INTEGER,
    language VARCHAR(10) DEFAULT 'en',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    version INTEGER DEFAULT 1, -- For content versioning
    parent_content_id UUID REFERENCES content(id), -- For content iterations/revisions
    is_final BOOLEAN DEFAULT false,
    quality_score DECIMAL(3,2) -- AI-assessed quality score 0.00-10.00
);

-- Approvals table: Track approval workflows
CREATE TABLE IF NOT EXISTS approvals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    content_id UUID REFERENCES content(id) ON DELETE CASCADE,
    request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
    approver_id VARCHAR(255) NOT NULL,
    approver_email VARCHAR(255) NOT NULL,
    approval_status VARCHAR(50) NOT NULL DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'changes_requested'
    approval_level INTEGER DEFAULT 1, -- For multi-level approval workflows
    comments TEXT,
    approved_at TIMESTAMP WITH TIME ZONE,
    rejected_at TIMESTAMP WITH TIME ZONE,
    deadline TIMESTAMP WITH TIME ZONE,
    approval_token VARCHAR(255) UNIQUE, -- For email-based approvals
    notification_sent BOOLEAN DEFAULT false,
    reminder_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Publishing logs table: Track where and when content was published
CREATE TABLE IF NOT EXISTS publishing_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    content_id UUID REFERENCES content(id) ON DELETE CASCADE,
    request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
    platform VARCHAR(100) NOT NULL, -- 'twitter', 'linkedin', 'facebook', 'instagram', 'blog', 'email', etc.
    platform_post_id VARCHAR(255), -- The ID returned by the platform after posting
    platform_url TEXT, -- URL to the published content
    publish_status VARCHAR(50) NOT NULL DEFAULT 'scheduled', -- 'scheduled', 'published', 'failed', 'deleted'
    scheduled_at TIMESTAMP WITH TIME ZONE,
    published_at TIMESTAMP WITH TIME ZONE,
    failed_at TIMESTAMP WITH TIME ZONE,
    error_message TEXT,
    platform_response JSONB, -- Store the full response from the platform API
    engagement_data JSONB, -- Store likes, shares, comments, etc. (updated via webhooks or polling)
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Performance metrics table: Store performance data and analytics
CREATE TABLE IF NOT EXISTS performance_metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    content_id UUID REFERENCES content(id) ON DELETE CASCADE,
    publishing_log_id UUID REFERENCES publishing_logs(id) ON DELETE CASCADE,
    metric_type VARCHAR(100) NOT NULL, -- 'engagement', 'reach', 'conversion', 'click_through', etc.
    metric_name VARCHAR(100) NOT NULL, -- 'likes', 'shares', 'comments', 'views', 'clicks', 'conversions', etc.
    metric_value DECIMAL(15,4) NOT NULL,
    metric_unit VARCHAR(50), -- 'count', 'percentage', 'rate', 'currency', etc.
    measurement_date TIMESTAMP WITH TIME ZONE NOT NULL,
    platform VARCHAR(100), -- Platform where this metric was measured
    source VARCHAR(100), -- 'platform_api', 'google_analytics', 'manual_entry', etc.
    additional_data JSONB, -- Store any additional metric metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_requests_status ON requests(status);
CREATE INDEX IF NOT EXISTS idx_requests_created_at ON requests(created_at);
CREATE INDEX IF NOT EXISTS idx_requests_request_type ON requests(request_type);
CREATE INDEX IF NOT EXISTS idx_requests_workflow_id ON requests(workflow_id);

CREATE INDEX IF NOT EXISTS idx_content_request_id ON content(request_id);
CREATE INDEX IF NOT EXISTS idx_content_content_type ON content(content_type);
CREATE INDEX IF NOT EXISTS idx_content_created_at ON content(created_at);
CREATE INDEX IF NOT EXISTS idx_content_is_final ON content(is_final);

CREATE INDEX IF NOT EXISTS idx_approvals_content_id ON approvals(content_id);
CREATE INDEX IF NOT EXISTS idx_approvals_status ON approvals(approval_status);
CREATE INDEX IF NOT EXISTS idx_approvals_approver_id ON approvals(approver_id);
CREATE INDEX IF NOT EXISTS idx_approvals_deadline ON approvals(deadline);

CREATE INDEX IF NOT EXISTS idx_publishing_logs_content_id ON publishing_logs(content_id);
CREATE INDEX IF NOT EXISTS idx_publishing_logs_platform ON publishing_logs(platform);
CREATE INDEX IF NOT EXISTS idx_publishing_logs_status ON publishing_logs(publish_status);
CREATE INDEX IF NOT EXISTS idx_publishing_logs_published_at ON publishing_logs(published_at);

CREATE INDEX IF NOT EXISTS idx_performance_metrics_content_id ON performance_metrics(content_id);
CREATE INDEX IF NOT EXISTS idx_performance_metrics_type_name ON performance_metrics(metric_type, metric_name);
CREATE INDEX IF NOT EXISTS idx_performance_metrics_measurement_date ON performance_metrics(measurement_date);
CREATE INDEX IF NOT EXISTS idx_performance_metrics_platform ON performance_metrics(platform);

-- Create a trigger to automatically update the updated_at column
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply the trigger to all tables that have an updated_at column
CREATE TRIGGER update_requests_updated_at BEFORE UPDATE ON requests FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_content_updated_at BEFORE UPDATE ON content FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_approvals_updated_at BEFORE UPDATE ON approvals FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_publishing_logs_updated_at BEFORE UPDATE ON publishing_logs FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Grant permissions to n8n user
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO n8n_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO n8n_user;
