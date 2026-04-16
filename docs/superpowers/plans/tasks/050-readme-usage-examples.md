# Task 050: README usage examples

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 049
**Blocks:** 051

## Goal

Expand the minimal README from task 003 into the public-facing README of a v1.0 plugin. Includes installation, quickstart, all four slash commands with real examples, architecture diagram, contribution pointer.

## Files

- Modify: `README.md`
- Create: `docs/install.md`
- Create: `docs/architecture.md`

## Steps

- [ ] **1. Replace `README.md`** with the full version

```markdown
# roblox-superpowers

Team-grade Roblox development workflow for Claude Code and other CLI agents. Extends [superpowers](https://github.com/obra/superpowers).

[![plugin-ci](https://github.com/<user>/roblox-superpowers/actions/workflows/plugin-ci.yml/badge.svg)](https://github.com/<user>/roblox-superpowers/actions/workflows/plugin-ci.yml)

---

## What it gives you

A disciplined pipeline for every Roblox change:

```
read Studio state via MCP   →   TDD in Luau   →   security + lint   →
visual-tier human gate      →   commit + push + PR with compliance artifacts
```

## Highlights

- **Scaffolds** new Roblox games or libraries with strict-Luau, Rojo, Wally, Lune, Selene, StyLua, Jest-Lua, CI, CODEOWNERS, SECURITY.md from day one.
- **Retrofits** existing projects non-destructively (idempotent `/roblox-adopt`).
- **Tiered testing**: Lune (fast pure logic) → Studio via MCP (service-dependent) → human playtest (visual/3D — AI refuses to certify).
- **Security**: Selene + a Roblox rule pack (`loadstring`, `require(assetId)`, unvalidated remotes, DataStore key safety, client-side HttpService) + gitleaks pre-push.
- **Team-grade**: Conventional Commits, CODEOWNERS, branch-protection guide, PR template, GitHub Actions CI, release + Wally publish workflows.
- **Cross-agent**: Claude Code primary, Gemini CLI and MiniMax via `AGENTS.md` fallback.

## Installation

See [docs/install.md](docs/install.md).

Short version:

```bash
# 1. Install roblox-superpowers plugin (alongside superpowers)
claude plugin install github:<user>/roblox-superpowers

# 2. Install the Roblox toolchain via Rokit
curl -L https://github.com/rojo-rbx/rokit/releases/latest/download/rokit-linux-x86_64.zip -o rokit.zip
unzip rokit.zip && ./rokit self-install

# 3. Install robloxstudio-mcp plugin in Roblox Studio
#    https://github.com/boshyxd/robloxstudio-mcp
```

## Quickstart

### New game

```bash
cd ~/projects
mkdir MyGame && cd MyGame
claude /roblox-scaffold
# Answer prompts; Rojo/Wally/CI wired on completion.
```

### Implement a feature

```bash
claude /roblox-feature "add a double-jump with configurable height"
```

The agent will:
1. Read Studio state (MCP) and classify the change's tier.
2. Write a failing test (Jest-Lua).
3. Watch it fail (RED).
4. Implement the minimum code.
5. Watch it pass (GREEN).
6. Run Selene / StyLua / gitleaks / AST security rules.
7. If visual → ask you to playtest, record your timestamped confirmation.
8. Compose a Conventional Commit, push, open a PR whose body is a compliance artifact, dispatch `luau-code-reviewer`.
9. Watch CI, report status.

### Retrofit existing project

```bash
cd ~/projects/ExistingGame
claude /roblox-adopt
# Shows dry-run diff; you confirm; only missing pieces are added.
```

### Release a library

```bash
cd ~/projects/MyLib
claude /roblox-release patch
# Bumps wally.toml version, updates CHANGELOG, tags v0.1.3, pushes.
# GitHub Actions handles wally publish + release notes.
```

## Slash commands

| Command | Purpose |
|---|---|
| `/roblox-feature <description>` | The "big red button". Full pipeline end-to-end. |
| `/roblox-scaffold` | Bootstrap new game or library. |
| `/roblox-adopt` | Retrofit existing project. |
| `/roblox-release <patch\|minor\|major\|vX.Y.Z>` | Tag + release. |

## Skills

All skills can be invoked directly (not only via commands):

- `using-roblox-superpowers` (entry/discovery)
- `scaffolding-roblox-project`
- `adopting-roblox-superpowers`
- `reading-roblox-state`
- `luau-tdd`
- `roblox-security-check`
- `verifying-visual-tier`
- `roblox-commit-flow`
- `release-roblox-project`
- `roblox-feature-workflow` (orchestrator)

## Architecture

See [docs/architecture.md](docs/architecture.md).

## MCP permission model

| Role | Recommended MCP Edition |
|---|---|
| All engineers | **Inspector** (21 read-only tools) — safe default |
| Tech leads / maintainers | Standard (Still: never edit scripts via MCP) |
| CI | None |

See [SECURITY.md](SECURITY.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and the `docs/superpowers/plans/` directory for the implementation plan and task tracker.

## License

MIT — see [LICENSE](LICENSE).
```

- [ ] **2. Create `docs/install.md`**

```markdown
# Install guide

## 1. Prerequisite — Claude Code (or another supported CLI)

- [Claude Code](https://claude.com/claude-code) — primary target.
- Gemini CLI — supported via `GEMINI.md`.
- MiniMax / other CLIs — supported via `AGENTS.md` fallback.

## 2. Install plugins

```bash
# superpowers (recommended, for full TDD/review discipline)
claude plugin install github:obra/superpowers

# roblox-superpowers
claude plugin install github:<user>/roblox-superpowers
```

## 3. Install Roblox toolchain via Rokit

Rokit manages per-project toolchains.

**macOS / Linux:**
```bash
curl -L https://github.com/rojo-rbx/rokit/releases/latest/download/rokit-linux-x86_64.zip -o rokit.zip
unzip rokit.zip
./rokit self-install
```

**Windows:** download the Windows zip from the same Releases page and run `rokit self-install.exe`.

Verify:
```bash
rokit --version
```

Scaffolded projects pin their tool versions in `rokit.toml`; running `rokit install` in a project dir installs exactly those versions.

## 4. Install robloxstudio-mcp

Follow https://github.com/boshyxd/robloxstudio-mcp#installation.

Verify: open Roblox Studio; the robloxstudio-mcp plugin indicator should show "Connected".

### MCP edition choice

| Use case | Edition |
|---|---|
| Individual engineer | **Inspector** (read-only; 21 tools incl. playtest control) |
| Studio admin / maintainer | Standard (can write, but **must not edit scripts** — Rojo owns scripts) |
| CI | None |

## 5. Install gitleaks (optional but recommended)

```bash
# macOS
brew install gitleaks
# Linux
wget https://github.com/gitleaks/gitleaks/releases/latest/download/gitleaks_linux_x64.tar.gz
tar -xf gitleaks_linux_x64.tar.gz && sudo mv gitleaks /usr/local/bin/
# Windows — download from releases page
```

## 6. Verify

```bash
cd /tmp
mkdir verify-rs && cd verify-rs
claude /roblox-scaffold
# Follow prompts; at the end, run:
rokit install
wally install
lune run tests/run-all.luau
```

If all tests pass and Rojo serves into Studio cleanly, you're ready.
```

- [ ] **3. Create `docs/architecture.md`**

```markdown
# Architecture

## Extension model

`roblox-superpowers` is a standalone Claude Code plugin that depends on `superpowers` as a sibling — **not a fork**. Roblox-specific skills invoke superpowers skills as sub-skills (e.g., `luau-tdd` → `superpowers:test-driven-development`). If superpowers is missing, skills degrade gracefully with a hint.

## Cross-agent compatibility

Every skill ships three doc faces:
- `SKILL.md` — Claude Code
- `AGENTS.md` — MiniMax and generic CLIs
- `GEMINI.md` — Gemini CLI

Tool-name mappings per agent live in `references/`.

## Pipeline

```
      ┌────────────────────────┐
      │ /roblox-feature "..."  │
      └────────────┬───────────┘
                   ▼
         roblox-feature-workflow (orchestrator)
                   │
    ┌──────────────┴──────────────────────┐
    ▼                                      ▼
  Scaffold / Adopt               Read Studio state (MCP)
  (if needed)                            │
                                         ▼
                                Classify tier (1/2/3)
                                         │
            ┌────────────────────────────┴──────────────────┐
            ▼ Tier 1 or 2                                    ▼ Tier 3
          luau-tdd (Lune or Studio-via-MCP)         verifying-visual-tier
                                                    (human plays, confirms)
            └────────────────────────────┬──────────────────┘
                                         ▼
                                roblox-security-check
                                 (Selene + AST rules
                                  + StyLua + gitleaks)
                                         │
                                         ▼
                                roblox-commit-flow
                                  commit + push + PR
                                  (body = checkpoint artifacts)
                                         │
                                         ▼
                           Dispatch luau-code-reviewer
                                         │
                                         ▼
                                    Watch CI
```

## Compliance artifacts

Every stage writes a JSON file to `.roblox-superpowers/checkpoints/<run-id>/`:

- `context.json` — what was read from Studio
- `tier-classification.json` — recommended tier + hits
- `tests.json` — Lune + Studio-via-MCP pass/total
- `security.json` — tool-by-tool pass/fail + violations
- `visual-tier.json` — human confirmations + override flag
- `drift.json` — Studio/git divergence check

The commit-flow aggregator reads all six and builds the PR body.

## Source-of-truth rules

- **Scripts**: Rojo only. Never edit via MCP, even with Standard edition.
- **Wally deps**: git tracks `wally.toml`; `Packages/` is gitignored.
- **Place files** (`.rbxl`): CI builds from `default.project.json`; binary commits avoided.
- **Config files** (`rokit.toml`, `selene.toml`, etc.): git is authoritative.

## Tier model

| Tier | Surface area | Tooling |
|---|---|---|
| 1 | Pure Luau — math, data, state machines, serialization | Jest-Lua + Lune (sub-second loop) |
| 2 | Roblox services — DataStore, Players, RemoteEvents | Jest-Lua + Studio via MCP (seconds) |
| 3 | Visual — animations, VFX, physics, UI layout | Human playtest with timestamped confirmation |

AI **cannot** certify Tier 3 work. This is documented, not a loophole.
```

## Verification

- README is publication-ready.
- `docs/install.md` and `docs/architecture.md` exist.
- All internal links work (`lychee-action` in CI will catch broken ones).

## Commit

```bash
git add README.md docs/install.md docs/architecture.md
git commit -m "docs: full README + install + architecture guides"
```
