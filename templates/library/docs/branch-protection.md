# Branch protection for `main`

Recommended on GitHub (Settings → Branches → `main`):

- [x] Require PR with 1+ approvals
- [x] Require review from Code Owners
- [x] Required status check: `ci / lint-and-test` (both matrix entries)
- [x] Require branches up to date
- [x] Require signed commits (recommended)
- [ ] Allow force pushes (leave unchecked)
- [ ] Allow deletions (leave unchecked)

For release-critical libraries also enable:
- Linear history required
- Restrict pushes to release bots
