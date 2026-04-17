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
