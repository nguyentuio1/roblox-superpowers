# Recommended branch protection for `main`

Configure on GitHub (Settings → Branches → Add rule for `main`):

- [x] Require pull request before merging
  - [x] Require approvals: **1** (or 2 for critical repos)
  - [x] Dismiss stale PR approvals when new commits are pushed
  - [x] Require review from Code Owners (requires CODEOWNERS file — already present)
- [x] Require status checks to pass before merging
  - Required checks:
    - `ci / lint-and-test`
- [x] Require branches to be up to date before merging
- [x] Require conversation resolution before merging
- [x] Require signed commits (recommended for team repos)
- [x] Do not allow bypassing the above settings
- [ ] Allow force pushes (leave unchecked for shared history)
- [ ] Allow deletions (leave unchecked)

For high-stakes repos also enable:
- Require linear history
- Restrict who can push to matching branches (limit to release bots)
