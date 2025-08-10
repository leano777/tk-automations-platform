# ⚡ Quick Reference Guide - Tradekeep N8N Git Workflows

## 📖 Overview

### What
A concise, at-a-glance command and policy guide for day-to-day Git workflow with this repo.

### Why
To reduce friction, speed up common actions, and keep contributions consistent.

## 🚀 Daily Commands

### Starting New Work
```bash
git checkout master
git pull origin master
git checkout -b feature/your-feature-name
```

### Saving Progress
```bash
git add .
git commit -m "feat(scope): description of changes"
git push origin feature/your-feature-name
```

### Creating Pull Request
1. Push your feature branch (see above)
2. Go to repository hosting platform (GitHub/GitLab)
3. Create pull request from `feature/your-feature-name` → `master`
4. Request review from team members
5. Merge after approval

## 📁 Directory Usage

| Directory | Purpose | Usage |
|-----------|---------|-------|
| `/workflows/raw/` | Experimental workflows | Place draft workflows here for testing |
| `/workflows/production/` | Production-ready workflows | Only tested, stable workflows |
| `/docs/` | Documentation | Policies, guides, and references |

## 📝 Commit Types

| Type | Usage | Example |
|------|-------|---------|
| `feat` | New workflow/feature | `feat(automation): add customer onboarding` |
| `fix` | Bug fixes | `fix(webhook): correct response handling` |
| `docs` | Documentation | `docs(readme): update setup instructions` |
| `refactor` | Code improvements | `refactor(workflow): optimize data processing` |
| `chore` | Maintenance | `chore(deps): update n8n version` |

## 🌟 Workflow States

### Development Flow
```
Raw Workflow → Test → Debug → Test → Production → Deploy
     ↓             ↑        ↓        ↑         ↓
  /raw/           Fix    /raw/     Fix   /production/
```

### Git Flow
```
feature/branch → Pull Request → Review → Merge → master
      ↓             ↓            ↓        ↓        ↓
   commits      discussion   approval  merge   deploy
```

## 🛡️ Branch Protection

**Protected Branch**: `master`
- ✅ Requires pull request reviews
- ✅ Dismisses stale reviews
- ✅ Requires status checks
- ❌ No direct pushes allowed

## 🚨 Emergency Procedures

### Hotfix
```bash
git checkout master
git checkout -b hotfix/critical-fix
# Make minimal changes
git push origin hotfix/critical-fix
# Create urgent pull request
```

### Rollback
1. Identify last good commit: `git log --oneline`
2. Create rollback branch: `git checkout -b rollback/issue-description`
3. Revert changes: `git revert <commit-hash>`
4. Create pull request for rollback

## 🔍 Common Issues & Solutions

### Merge Conflicts
```bash
git checkout master
git pull origin master
git checkout your-feature-branch
git rebase master
# Resolve conflicts, then:
git rebase --continue
```

### Accidental Commit to Master
```bash
# If not pushed yet:
git reset --soft HEAD~1
git checkout -b feature/correct-branch
git commit -m "your commit message"

# If already pushed, contact team lead
```

### Lost Changes
```bash
# Find lost commits:
git reflog
git checkout <lost-commit-hash>
git checkout -b recover/lost-changes
```

## 📊 Repository Status Commands

```bash
git status                    # Current status
git branch                   # List branches  
git log --oneline -10        # Recent commits
git diff                     # Uncommitted changes
git diff --staged            # Staged changes
```

## 🔗 Integration with n8n

### Exporting Workflows
1. In n8n UI: Settings → Export
2. Save to `/workflows/raw/` for testing
3. Test thoroughly
4. Move to `/workflows/production/` when ready

### Importing Workflows
1. In n8n UI: Settings → Import
2. Select workflow from appropriate directory
3. Verify all nodes and credentials
4. Test execution

## 👥 Team Collaboration

### Before Starting Work
- [ ] Check for existing feature branches
- [ ] Communicate with team about changes
- [ ] Review recent commits for conflicts

### During Development
- [ ] Commit frequently with clear messages
- [ ] Push regularly to share progress
- [ ] Update documentation as needed

### Before Pull Request
- [ ] Test workflow thoroughly
- [ ] Update relevant documentation
- [ ] Ensure branch is up to date with master
- [ ] Write clear PR description

## 📞 Getting Help

1. **Check Documentation**: `docs/GIT-WORKFLOW-POLICY.md`
2. **Search Issues**: Look for similar problems
3. **Ask Team**: Tag relevant team members
4. **Create Issue**: For bugs or feature requests

---
💡 **Pro Tip**: Keep this guide bookmarked for quick reference during development!
