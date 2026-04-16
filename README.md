# roblox-superpowers

Team-grade Roblox development workflow for Claude Code and other CLI agents. Extends [superpowers](https://github.com/obra/superpowers).

## What it does

A disciplined pipeline for Roblox dev:

**read Studio via MCP → TDD in Luau → security/lint → visual-tier human gate → commit/PR/CI**

Scaffolds new games or libraries with strict Luau, Conventional Commits, CODEOWNERS, CI, and SECURITY.md from day one. Retrofits existing Roblox projects non-destructively.

## Requirements

- [Rojo](https://rojo.space/), [Wally](https://wally.run/), [Rokit](https://github.com/rojo-rbx/rokit), [Lune](https://lune-org.github.io/docs), [Selene](https://kampfkarren.github.io/selene/), [StyLua](https://github.com/JohnnyMorganz/StyLua), [gitleaks](https://github.com/gitleaks/gitleaks)
- [robloxstudio-mcp](https://github.com/boshyxd/robloxstudio-mcp) (Inspector edition recommended)
- `superpowers` plugin (recommended, not strictly required)

## Install

See `docs/install.md`.

## Quick start

```bash
# new game
claude /roblox-scaffold

# retrofit existing project
claude /roblox-adopt

# implement a feature end-to-end
claude /roblox-feature "add double-jump to character"

# publish a library release
claude /roblox-release
```

## License

MIT — see [LICENSE](LICENSE).
