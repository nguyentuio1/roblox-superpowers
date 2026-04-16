---
name: scaffolding-roblox-project
description: Agent-neutral — bootstrap a new Roblox game or library from the roblox-superpowers templates with strict-Luau, CI, CODEOWNERS, and security baseline from day one.
---

# scaffolding-roblox-project

## When to invoke

- User says "start a new Roblox project / game / library", "create a new game", etc.
- `/roblox-scaffold` slash command.
- First step of `/roblox-feature` when no `default.project.json` exists in the cwd.

## Prerequisites

User must have Rokit installed (one-time setup per engineer). If missing, tell them:

> Install Rokit: https://github.com/rojo-rbx/rokit/releases
> Then `rokit self-install` once.

## Steps

### 1. Ask the user

- **Game or library?** (`game` / `library`)
- **Project name** — PascalCase, no spaces (e.g., `MyAwesomeGame`, `PromiseUtils`).
- **Target directory** — absolute path. Must be empty or non-existent.
- **Wally scope** — your Wally org (e.g., your GitHub username lowercase). Optional for games; required for publishable libraries.
- **Author name** — for LICENSE.
- **GitHub org** — for CODEOWNERS (fallback: same as Wally scope).
- **Contact domain** — for `security@<domain>` in SECURITY.md.
- **Project description** — one-line summary (library only).
- **License** — `MIT` (default), `Apache-2.0`, `GPL-3.0`, or `custom` (user handles the LICENSE file themselves).

### 2. Materialize

```bash
vars='{"PROJECT_NAME":"<name>","WALLY_SCOPE":"<scope>","AUTHOR":"<author>","GITHUB_ORG":"<org>","CONTACT_DOMAIN":"<domain>","PROJECT_DESCRIPTION":"<desc>","LICENSE":"MIT"}'
lune run skills/scaffolding-roblox-project/scripts/scaffold.luau game /path/to/target "$vars"
```

### 3. Initialize git

```bash
cd /path/to/target
git init -b main
git add .
git commit -m "chore: initial scaffold via roblox-superpowers"
```

### 4. Install tools + deps

```bash
rokit install
wally install
```

### 5. Run the initial test suite

```bash
lune run tests/run-all.luau
```

Expected: all example tests PASS. If anything fails, the scaffold is broken — file an issue against roblox-superpowers.

### 6. Remind the user about branch protection

Link them to `docs/branch-protection.md` and tell them to configure it on GitHub after pushing.

## Do not

- Do not overwrite existing non-empty directories. Use `adopting-roblox-superpowers` instead.
- Do not commit LICENSE.template — it must be converted or removed before commit.
- Do not skip running the initial test suite.
