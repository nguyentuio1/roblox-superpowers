# Task 051: v1.0.0 release prep

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 049, 050
**Blocks:** —

## Goal

Ship v1.0.0. Tag, release notes, final CHANGELOG entry, version bumps in `package.json` + `plugin.json`, announcement-ready state.

## Files

- Modify: `package.json` (version → `1.0.0`)
- Modify: `plugin.json` (version → `1.0.0`)
- Modify: `CHANGELOG.md` (move `[Unreleased]` under `[1.0.0] - <today>`)
- Create: `docs/release-notes/v1.0.0.md`

## Steps

- [ ] **1. Run the full plugin self-test one more time**

```bash
bash tests/live/phase-1-smoke.sh
bash tests/live/phase-2-integration.sh
bash tests/live/phase-3-tdd-e2e.sh
bash tests/live/phase-4-e2e.sh
```

All must pass. If not, fix before releasing.

- [ ] **2. Bump version in `package.json`**

```json
{
  "name": "roblox-superpowers",
  "version": "1.0.0",
  ...
}
```

- [ ] **3. Bump version in `plugin.json`** — same change.

- [ ] **4. Update `CHANGELOG.md`** — move every entry under `[Unreleased]` into a new section:

```markdown
## [Unreleased]

## [1.0.0] - 2026-04-DD

### Added
- 10 skills: using-roblox-superpowers, scaffolding-roblox-project, adopting-roblox-superpowers, reading-roblox-state, luau-tdd, roblox-security-check, verifying-visual-tier, roblox-commit-flow, release-roblox-project, roblox-feature-workflow
- 4 slash commands: /roblox-feature, /roblox-scaffold, /roblox-adopt, /roblox-release
- 1 agent: luau-code-reviewer
- Game and library templates with strict Luau, CI, CODEOWNERS, SECURITY.md, branch-protection guide
- Custom Roblox Selene rule pack (loadstring, dynamic require, server LocalPlayer, unguarded RemoteEvent, DataStore key safety, client-side HttpService)
- Tiered testing model (Lune → Studio-via-MCP → human gate)
- Checkpoint artifact system; PR body built from all artifacts
- Pre-commit + pre-push hooks (lint, test, gitleaks)
- Cross-agent compatibility: Claude Code primary, Gemini via GEMINI.md, MiniMax via AGENTS.md
- MCP drift detection

### Security
- gitleaks pre-push as hard stop
- Roblox-specific AST security rules
- MCP read-only (Inspector edition) recommended for all engineers

### Documentation
- README, install guide, architecture guide
- Failure playbook
- Branch-protection configuration guide
```

- [ ] **5. Create `docs/release-notes/v1.0.0.md`**

```markdown
# roblox-superpowers v1.0.0

**First stable release.** A team-grade Roblox development workflow plugin for Claude Code and cross-agent CLIs.

## What's in 1.0

See [CHANGELOG.md](../../CHANGELOG.md).

## Design principles (for posterity)

- **Rojo is the single source of truth for scripts.** MCP reads; never writes scripts.
- **AI cannot see the 3D world.** Tier 3 changes require human playtest confirmation — the plugin refuses to claim visual work is "done" on its own.
- **Compliance is a first-class artifact.** Every PR body includes test, security, and visual-tier checkpoint data for reviewers.
- **TDD discipline inherited from superpowers.** Red → verify fail → green → verify pass. No exceptions.
- **Teams over individuals.** Conventional Commits, CODEOWNERS, branch-protection guide, Wally-publish workflow, strict Luau as table-stakes — not opt-in.

## Install

```bash
claude plugin install github:obra/superpowers
claude plugin install github:<user>/roblox-superpowers
```

Then see [docs/install.md](../install.md) for the Roblox toolchain + MCP setup.

## Feedback

Issues: https://github.com/<user>/roblox-superpowers/issues
Security: see [SECURITY.md](../../SECURITY.md)
```

- [ ] **6. Commit and tag**

```bash
git add package.json plugin.json CHANGELOG.md docs/release-notes/v1.0.0.md
git commit -m "chore(release): v1.0.0"
git tag -a v1.0.0 -m "roblox-superpowers v1.0.0 — first stable release"
```

- [ ] **7. Push and let CI do the release**

```bash
git push origin main --follow-tags
```

Expected:
- `plugin-ci` workflow runs and passes.
- A GitHub release `v1.0.0` appears with the release-notes file as its body.

- [ ] **8. Mark task 051 complete** in the status tracker (all tasks completed!).

- [ ] **9. Announce** (optional, human action)

- Post to DevForum / social.
- Open a PR against `claude-plugins-official` to add the plugin (if/when the registry supports community plugins).

## Verification

- All 4 phase live-tests pass.
- Version bumped to 1.0.0 everywhere.
- CHANGELOG finalized.
- Tag created and pushed.
- GitHub release appears.

## Commit

Already handled above. Final tag:

```bash
git tag -a v1.0.0 -m "roblox-superpowers v1.0.0 — first stable release"
git push origin v1.0.0
```

## 🎉

Congratulations. You've shipped a full, team-grade Roblox development plugin.
