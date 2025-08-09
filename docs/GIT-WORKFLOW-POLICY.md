# Git Workflow Policy - TradekeepN8N

## Overview
This repository follows a **feature-branch → pull-request → merge to production** policy to ensure safe iteration and collaboration for n8n workflow development.

## Branch Structure

### Main Branches
- **`main`** - Production-ready workflows (protected)
- **`develop`** - Integration branch for ongoing development
- **`feature/*`** - Feature development branches

### Directory Structure
```
/workflows/raw/        # Draft workflows, experimental code
/workflows/production/ # Tested, production-ready workflows
/docs/                 # Documentation and policies
```

## Workflow Process

### 1. Starting New Work
```bash
# Ensure you're on the latest main
git checkout main
git pull origin main

# Create a new feature branch
git checkout -b feature/your-feature-name
```

### 2. Development Process
- Work in `/workflows/raw/` for experimental workflows
- Test thoroughly before promoting to production
- Commit frequently with descriptive messages
- Use conventional commit format: `type(scope): description`

### 3. Pull Request Process
```bash
# Push your feature branch
git push origin feature/your-feature-name

# Create pull request via GitHub/GitLab interface
# Request review from team members
```

### 4. Review Requirements
- [ ] Code review by at least one team member
- [ ] Workflow tested in development environment
- [ ] Documentation updated if needed
- [ ] No merge conflicts with main

### 5. Merging to Production
- Only merge through approved pull requests
- Use "Squash and merge" for clean history
- Delete feature branch after merge
- Update production workflows in `/workflows/production/`

## Commit Message Guidelines

### Format
```
type(scope): short description

Longer description if needed
```

### Types
- `feat`: New workflow or feature
- `fix`: Bug fix in workflow
- `docs`: Documentation changes
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### Examples
```
feat(workflow): add customer onboarding automation
fix(api): correct webhook response handling
docs(readme): update installation instructions
```

## Branch Protection Rules

### Main Branch Protection
- Require pull request reviews
- Dismiss stale reviews when new commits are pushed
- Require status checks to pass
- Restrict who can push to matching branches
- Require branches to be up to date before merging

### Development Guidelines
1. **Never commit directly to main**
2. **Always use feature branches**
3. **Test workflows in development environment first**
4. **Write descriptive commit messages**
5. **Keep pull requests focused and small**
6. **Update documentation with workflow changes**

## Emergency Hotfixes

For critical production issues:
```bash
# Create hotfix branch from main
git checkout main
git checkout -b hotfix/critical-issue-name

# Make minimal necessary changes
# Create pull request immediately
# Merge after expedited review
```

## Workflow Testing

### Before Pull Request
- [ ] Workflow imports successfully in n8n
- [ ] All nodes execute without errors
- [ ] Test data flows correctly through all paths
- [ ] Error handling works as expected
- [ ] Performance is acceptable

### Production Deployment
- [ ] Backup current production workflows
- [ ] Import new workflows during maintenance window
- [ ] Verify all connections and credentials
- [ ] Test with real data in staging environment
- [ ] Monitor for 24 hours after deployment

## Best Practices

### File Organization
- Keep workflows in appropriate directories
- Use descriptive filenames
- Include version numbers in workflow names
- Maintain backup copies of critical workflows

### Documentation
- Document all custom nodes and functions
- Include setup instructions for new workflows
- Maintain changelog for major updates
- Document any external dependencies

### Security
- Never commit credentials or API keys
- Use environment variables for sensitive data
- Review workflow permissions regularly
- Follow principle of least privilege

## Troubleshooting

### Common Issues
1. **Merge Conflicts**: Always sync with main before creating PR
2. **Failed Imports**: Validate JSON syntax and n8n version compatibility
3. **Missing Dependencies**: Document all required nodes and credentials
4. **Performance Issues**: Profile workflows with large datasets

### Getting Help
- Create issues in GitHub for bugs or questions
- Use discussions for workflow design questions
- Tag team members for urgent issues
- Refer to n8n documentation for node-specific issues

---

**Remember**: This workflow is designed to prevent production issues and enable safe collaboration. When in doubt, create a pull request and ask for review!
