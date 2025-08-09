# TradekeepN8N Workflows Repository

This repository contains n8n workflows for TradekeepN8N automation systems, following a structured Git workflow for safe collaboration and deployment.

## 🏗️ Repository Structure

```
├── workflows/
│   ├── raw/                    # Draft and experimental workflows
│   └── production/             # Production-ready workflows
│       ├── tk-brand-content-sequence-generator.json
│       └── tk-brand-full-workflow.json
├── docs/
│   └── GIT-WORKFLOW-POLICY.md  # Detailed workflow guidelines
├── .gitignore
├── WORKFLOWS-README.md
└── [existing n8n setup files]
```

## 🚀 Quick Start

### Prerequisites
- Git installed and configured
- n8n instance running (see existing setup files)
- Access to this repository

### Initial Setup
```bash
# Clone the repository
git clone [repository-url] tradekeep-n8n
cd tradekeep-n8n

# Check current branch and status
git status
git branch
```

## 📋 Workflow Development Process

### 1. Start New Feature
```bash
# Create and switch to feature branch
git checkout -b feature/your-workflow-name

# Work on workflows in /workflows/raw/ directory
```

### 2. Development Guidelines
- **Raw Workflows**: Place experimental workflows in `/workflows/raw/`
- **Testing**: Thoroughly test in development environment
- **Documentation**: Update docs when adding new features
- **Commit Often**: Use descriptive commit messages

### 3. Production Promotion
```bash
# Move tested workflow to production
cp workflows/raw/your-workflow.json workflows/production/

# Commit changes
git add .
git commit -m "feat(workflow): add new automation workflow"

# Push feature branch
git push origin feature/your-workflow-name
```

### 4. Pull Request Process
1. Create pull request from feature branch to `main`
2. Request review from team members
3. Address any feedback
4. Merge after approval

## 📁 Current Workflows

### Production Workflows
- **`tk-brand-content-sequence-generator.json`** - Brand content sequence automation
- **`tk-brand-full-workflow.json`** - Complete brand workflow automation

## 🔄 Git Workflow Policy

This repository follows a **feature-branch → pull-request → merge to production** policy:

- **Main Branch**: Production-ready code only
- **Feature Branches**: All development work
- **Pull Requests**: Required for all changes to main
- **Code Review**: Required before merging

📖 **[Read Full Policy](docs/GIT-WORKFLOW-POLICY.md)**

## 🛡️ Branch Protection

The `main` branch is protected with the following rules:
- Require pull request reviews
- Dismiss stale reviews when new commits are pushed
- Require status checks to pass
- Restrict direct pushes to main branch

## 🔧 Common Commands

### Daily Workflow
```bash
# Start new work
git checkout main
git pull origin main
git checkout -b feature/new-feature

# Save progress
git add .
git commit -m "type(scope): description"

# Share work
git push origin feature/new-feature
```

### Workflow Import/Export
```bash
# Export from n8n (manual process through UI)
# Save to appropriate directory based on stability

# Import to n8n (manual process through UI)
# Test thoroughly before production use
```

## 📝 Commit Message Format

Use conventional commits:
```
type(scope): description

Examples:
feat(workflow): add customer onboarding automation
fix(api): correct webhook response handling
docs(readme): update setup instructions
```

## 🚨 Emergency Procedures

### Hotfix Process
```bash
# Create hotfix branch from main
git checkout main
git checkout -b hotfix/critical-fix

# Make minimal necessary changes
# Create pull request immediately
# Merge after expedited review
```

### Rollback Production Workflow
1. Identify last known good version
2. Export current workflow as backup
3. Import previous version
4. Create hotfix branch to address root cause

## 🔍 Troubleshooting

### Common Issues
- **Import Failures**: Check JSON syntax and n8n version compatibility
- **Missing Nodes**: Ensure all custom nodes are installed
- **Credential Issues**: Verify all credentials are configured
- **Merge Conflicts**: Sync with main before creating PR

### Getting Help
- Check `docs/GIT-WORKFLOW-POLICY.md` for detailed guidelines
- Create GitHub issues for bugs or questions
- Contact team members for urgent issues

## 🔒 Security Notes

- Never commit credentials or API keys
- Use environment variables for sensitive data
- Review workflow permissions regularly
- Follow principle of least privilege

## 📊 Monitoring and Maintenance

- Monitor workflow performance after deployment
- Regular backups of production workflows
- Quarterly review of workflow efficiency
- Update documentation with changes

---

**Need Help?** Check the [Git Workflow Policy](docs/GIT-WORKFLOW-POLICY.md) or create an issue for support.
