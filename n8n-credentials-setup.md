# N8N Credentials Setup Guide

Once your N8N instance is running, follow these steps to configure all necessary credentials for your automation workflows.

## Access N8N Interface

1. **Start Docker Desktop** (make sure it's running)
2. **Start the services**: `docker-compose up -d`
3. **Access N8N**: Open https://localhost in your browser
4. **Accept SSL warning** (for self-signed certificate)
5. **Complete initial setup** with your admin credentials

## Credential Configuration

Navigate to **Settings** > **Credentials** in N8N and create the following credentials:

---

### 1. OpenAI API
**Credential Name**: `OpenAI_API`
**Type**: HTTP Request Node > Generic Credential Type > Header Auth

- **Name**: Authorization
- **Value**: `Bearer YOUR_OPENAI_API_KEY`

**How to get OpenAI API Key**:
- Visit https://platform.openai.com/api-keys
- Create new secret key
- Copy the key (starts with `sk-`)

---

### 2. Twitter API v2
**Credential Name**: `Twitter_API`
**Type**: Twitter API

Required fields:
- **Consumer Key**: Your Twitter app's API key
- **Consumer Secret**: Your Twitter app's API secret key
- **Access Token**: Your Twitter app's access token
- **Access Token Secret**: Your Twitter app's access token secret

**How to get Twitter API credentials**:
- Visit https://developer.twitter.com/
- Create a new app or use existing app
- Navigate to "Keys and tokens" section
- Generate API keys and access tokens

---

### 3. LinkedIn Marketing API
**Credential Name**: `LinkedIn_API`
**Type**: OAuth2 API

Configuration:
- **Grant Type**: Authorization Code
- **Authorization URL**: `https://www.linkedin.com/oauth/v2/authorization`
- **Access Token URL**: `https://www.linkedin.com/oauth/v2/accessToken`
- **Client ID**: Your LinkedIn app's client ID
- **Client Secret**: Your LinkedIn app's client secret
- **Scope**: `w_member_social,r_liteprofile,r_emailaddress`
- **Auth URI Query Parameters**: Add `state` with a random value

**How to get LinkedIn API credentials**:
- Visit https://www.linkedin.com/developers/
- Create a new app
- Add "Marketing Developer Platform" product
- Get Client ID and Client Secret from "Auth" tab

---

### 4. Meta/Instagram Graph API
**Credential Name**: `Meta_API`
**Type**: OAuth2 API

Configuration:
- **Grant Type**: Authorization Code
- **Authorization URL**: `https://www.facebook.com/v18.0/dialog/oauth`
- **Access Token URL**: `https://graph.facebook.com/v18.0/oauth/access_token`
- **Client ID**: Your Meta app's App ID
- **Client Secret**: Your Meta app's App Secret
- **Scope**: `pages_manage_posts,pages_read_engagement,instagram_basic,instagram_content_publish`

**How to get Meta API credentials**:
- Visit https://developers.facebook.com/
- Create a new app
- Add Instagram Basic Display and/or Instagram Graph API
- Get App ID and App Secret from app dashboard

---

### 5. Slack Webhook
**Credential Name**: `Slack_Webhook`
**Type**: Webhook URL (or use HTTP Request with webhook URL)

Configuration:
- **Webhook URL**: `https://hooks.slack.com/services/YOUR/WEBHOOK/URL`

**How to get Slack webhook**:
- Visit https://api.slack.com/apps
- Create new app or select existing app
- Go to "Incoming Webhooks"
- Activate incoming webhooks
- Add new webhook to workspace
- Copy webhook URL

---

### 6. PostgreSQL Database
**Credential Name**: `Automation_DB`
**Type**: Postgres

Configuration:
- **Host**: `postgres` (Docker container name)
- **Database**: `automation`
- **User**: `n8n_user`
- **Password**: `Tk4Brand3Seq#2025!AutoDb` (from .env file)
- **Port**: `5432`
- **SSL**: Disable

---

## Alternative: Buffer/Later API (Instead of direct social platform APIs)

If you prefer to use Buffer or Later for social media posting:

### Buffer API
**Credential Name**: `Buffer_API`
**Type**: HTTP Request Node > Generic Credential Type > Header Auth

- **Name**: Authorization
- **Value**: `Bearer YOUR_BUFFER_ACCESS_TOKEN`

### Later API
**Credential Name**: `Later_API`  
**Type**: HTTP Request Node > Generic Credential Type > Header Auth

- **Name**: Authorization
- **Value**: `Bearer YOUR_LATER_API_TOKEN`

---

## Testing Credentials

After setting up each credential, test them using simple N8N workflows:

1. **OpenAI Test**: Create a workflow with OpenAI node to generate simple text
2. **Twitter Test**: Create a workflow to post a test tweet
3. **Database Test**: Create a workflow to insert a test record
4. **Slack Test**: Send a test message to your Slack channel

## Security Best Practices

1. **Never share credentials** or commit them to version control
2. **Use environment variables** for sensitive data when possible
3. **Rotate API keys regularly** according to platform recommendations
4. **Monitor API usage** to detect unauthorized access
5. **Use least-privilege principles** - only request necessary permissions

## Common Issues and Solutions

### SSL Certificate Warnings
- This is expected with self-signed certificates
- For production, use Let's Encrypt certificates

### Database Connection Issues
- Ensure PostgreSQL container is running: `docker-compose ps postgres`
- Check connection using container name `postgres`, not `localhost`

### API Rate Limiting
- Be aware of each platform's rate limits
- Implement proper error handling and retry logic in workflows

### OAuth2 Redirect Issues
- For OAuth2 credentials, N8N needs to be accessible via HTTPS
- Use ngrok for local development if needed: `ngrok http 443`

---

## Next Steps

Once credentials are configured:

1. **Import existing workflows** from the workflow JSON files
2. **Test each workflow** with sample data
3. **Set up monitoring** and error handling
4. **Configure scheduling** for automated workflows
5. **Set up backup procedures** for workflows and data

For detailed workflow creation, refer to the N8N documentation at https://docs.n8n.io/
