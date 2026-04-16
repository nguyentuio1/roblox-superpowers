# Task 003: Top-level docs

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001
**Blocks:** 013

## Goal

Create the standard set of top-level documentation files every professional public repo needs.

## Files

- Create: `README.md`
- Create: `LICENSE` (MIT)
- Create: `CHANGELOG.md` (Keep-a-Changelog)
- Create: `CONTRIBUTING.md`
- Create: `SECURITY.md`
- Create: `CODE_OF_CONDUCT.md` (Contributor Covenant 2.1)

## Steps

- [ ] **1. Create `README.md`**

```markdown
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
```

- [ ] **2. Create `LICENSE` (MIT)**

```
MIT License

Copyright (c) 2026 <user>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **3. Create `CHANGELOG.md`**

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial plugin scaffolding.
```

- [ ] **4. Create `CONTRIBUTING.md`**

```markdown
# Contributing

Thanks for helping make `roblox-superpowers` better.

## Development rules

1. **TDD** — write a failing test first, then the minimal code to pass.
2. **Conventional Commits** — `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`.
3. **One PR per concern** — don't bundle unrelated changes.
4. **Update CHANGELOG** under `[Unreleased]`.
5. **Skill changes require skill-test coverage** — see `tests/README.md`.

## Running plugin self-tests

```bash
lune run tests/run-all.luau
```

## Pull request checklist

- [ ] Tests added/updated and passing
- [ ] Selene + StyLua clean
- [ ] CHANGELOG entry under `[Unreleased]`
- [ ] Skill changes: `SKILL.md` + `AGENTS.md` + `GEMINI.md` all updated
- [ ] Documentation updated if behavior changes
```

- [ ] **5. Create `SECURITY.md`**

```markdown
# Security policy

## Supported versions

| Version | Supported |
|---|---|
| Latest minor | ✅ |
| Older | ❌ |

## Reporting a vulnerability

Email: security@<user>.example (replace before publishing).

Do **not** open a public issue for security reports. You will receive acknowledgement within 72 hours.

## MCP permission model for adopters

`roblox-superpowers` uses [robloxstudio-mcp](https://github.com/boshyxd/robloxstudio-mcp). Studio admins should provision per-role:

| Role | MCP Edition | Notes |
|---|---|---|
| All engineers | **Inspector (read-only)** | 21 read tools incl. playtest control. Safe default. |
| Tech leads / maintainers | Standard | **Still must NOT edit scripts via MCP** — Rojo owns scripts. |
| CI | None | CI runs Lune only; never connects to Studio. |

Violations of the "Rojo owns scripts" rule create git/Studio drift and MUST be treated as incidents.
```

- [ ] **6. Create `CODE_OF_CONDUCT.md`** — use the [Contributor Covenant 2.1](https://www.contributor-covenant.org/version/2/1/code_of_conduct/) verbatim. Save it to `CODE_OF_CONDUCT.md`.

> Retrieval note: the content is ~2KB. Copy the text from https://www.contributor-covenant.org/version/2/1/code_of_conduct/code_of_conduct.md into this file.

- [ ] **7. Verify all files present**

```bash
ls README.md LICENSE CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md
```

Expected: all six files listed.

## Verification

All six docs exist, README renders cleanly (view in an editor with markdown preview).

## Commit

```bash
git add README.md LICENSE CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md
git commit -m "docs: add top-level docs (README, LICENSE, CHANGELOG, CONTRIBUTING, SECURITY, COC)"
```
