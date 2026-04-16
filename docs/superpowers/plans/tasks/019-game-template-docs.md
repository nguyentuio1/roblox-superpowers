# Task 019: Game template — docs, `.vscode/`, root files

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 015
**Blocks:** 024, 026

## Goal

Finish the game template with docs (README, CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT, LICENSE, branch-protection guide) and VSCode workspace settings.

## Files

- Create: `templates/game/README.md`
- Create: `templates/game/CHANGELOG.md`
- Create: `templates/game/CONTRIBUTING.md`
- Create: `templates/game/SECURITY.md`
- Create: `templates/game/CODE_OF_CONDUCT.md` (reference file)
- Create: `templates/game/LICENSE.template` (placeholder for user choice)
- Create: `templates/game/docs/branch-protection.md`
- Create: `templates/game/.vscode/settings.json`
- Create: `templates/game/.vscode/extensions.json`

## Steps

- [ ] **1. `templates/game/README.md`**

```markdown
# {{PROJECT_NAME}}

Roblox game, scaffolded with [roblox-superpowers](https://github.com/<user>/roblox-superpowers).

## Requirements

- [Rokit](https://github.com/rojo-rbx/rokit) installed (manages the Roblox CLI toolchain)
- Roblox Studio with [robloxstudio-mcp](https://github.com/boshyxd/robloxstudio-mcp) plugin
- Git + GitHub account

## Setup

```bash
rokit install     # installs rojo, wally, lune, selene, stylua
wally install     # installs Luau deps into Packages/
rojo serve        # in one terminal — keeps Studio synced
```

Open `default.project.json` in Studio via the Rojo plugin.

## Development loop

```bash
# In one terminal — Rojo keeps Studio synced with src/
rojo serve

# In another — run tests as you code
lune run tests/run-all.luau
```

Or use the `/roblox-feature` slash command in Claude Code to drive the full TDD pipeline.

## Directory layout

```
src/
├── client/    → StarterPlayerScripts/Client
├── server/    → ServerScriptService/Server
└── shared/    → ReplicatedStorage/Shared
tests/
├── jest.config.luau
├── run-all.luau      # Lune entry point
└── **/*.spec.luau    # Jest-Lua tests
```

## Branch protection

See `docs/branch-protection.md` for the recommended GitHub branch-protection setup.

## License

See `LICENSE`.
```

- [ ] **2. `templates/game/CHANGELOG.md`**

```markdown
# Changelog

All notable changes documented here. Follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Project scaffolded with roblox-superpowers.
```

- [ ] **3. `templates/game/CONTRIBUTING.md`**

```markdown
# Contributing

## Development rules (enforced by CI and pre-commit)

1. **TDD** — failing test first, minimal code to pass, refactor.
2. **Tier-classify every change** — Tier 1 (pure) / Tier 2 (service) / Tier 3 (visual). Tier 3 requires human playtest confirmation recorded in the PR body.
3. **Strict Luau** — every new module begins with `--!strict`.
4. **Conventional Commits** — `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`, `perf:`, `ci:`, `build:`, `style:`, `revert:`.
5. **Never `--no-verify` git hooks** without team approval.
6. **No secrets in commits** — gitleaks runs pre-push; a hit is a hard stop.

## Running locally

```bash
rokit install
wally install
lune run tests/run-all.luau
selene src tests
stylua --check src tests
```

## Pull requests

Use the template — don't delete sections. Fill in the tier checklist honestly.
```

- [ ] **4. `templates/game/SECURITY.md`**

```markdown
# Security policy

## Reporting a vulnerability

Email: `security@{{CONTACT_DOMAIN}}`. Acknowledgement within 72 hours.

Do **not** open a public issue for security reports.

## MCP permission roles

| Role | MCP Edition | Notes |
|---|---|---|
| All engineers | Inspector (read-only) | 21 read tools incl. playtest |
| Tech leads / maintainers | Standard | Must never edit scripts via MCP |
| CI | None | CI runs Lune only |

Violations of the "Rojo owns scripts" rule create drift between git and Studio and **must be treated as incidents**.
```

- [ ] **5. `templates/game/CODE_OF_CONDUCT.md`** — use Contributor Covenant 2.1 verbatim (see task 003 step 6).

- [ ] **6. `templates/game/LICENSE.template`**

```
<Choose a license at scaffold time. Suggested:>
- MIT: permissive, most common for Roblox indie work.
- Apache-2.0: permissive + patent grant.
- GPL-3.0: copyleft (consider carefully — affects distribution of modified versions).

Scaffolding skill prompts for the choice and writes LICENSE accordingly.
```

- [ ] **7. `templates/game/docs/branch-protection.md`**

```markdown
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
```

- [ ] **8. `templates/game/.vscode/settings.json`**

```json
{
    "editor.formatOnSave": true,
    "editor.defaultFormatter": "JohnnyMorganz.stylua",
    "files.eol": "\n",
    "files.insertFinalNewline": true,
    "files.trimTrailingWhitespace": true,
    "luau-lsp.require.mode": "relativeToFile",
    "luau-lsp.sourcemap.enabled": true,
    "luau-lsp.diagnostics.strictDatamodelTypes": true
}
```

- [ ] **9. `templates/game/.vscode/extensions.json`**

```json
{
    "recommendations": [
        "JohnnyMorganz.luau-lsp",
        "JohnnyMorganz.stylua",
        "Kampfkarren.selene-vscode",
        "evaera.vscode-rojo"
    ]
}
```

- [ ] **10. Verify**

```bash
ls templates/game/README.md templates/game/CHANGELOG.md templates/game/CONTRIBUTING.md templates/game/SECURITY.md templates/game/CODE_OF_CONDUCT.md templates/game/LICENSE.template templates/game/docs/branch-protection.md templates/game/.vscode/settings.json templates/game/.vscode/extensions.json
node -e "JSON.parse(require('fs').readFileSync('templates/game/.vscode/settings.json','utf8')); JSON.parse(require('fs').readFileSync('templates/game/.vscode/extensions.json','utf8')); console.log('OK')"
```

## Verification

All nine files exist; JSON parses.

## Commit

```bash
git add templates/game/README.md templates/game/CHANGELOG.md templates/game/CONTRIBUTING.md templates/game/SECURITY.md templates/game/CODE_OF_CONDUCT.md templates/game/LICENSE.template templates/game/docs/ templates/game/.vscode/
git commit -m "feat(templates): add game template docs + .vscode + branch-protection guide"
```
