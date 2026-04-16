# Task 041: `/roblox-release` slash command

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 043
**Blocks:** 049

## Goal

Wire up `/roblox-release` as a shortcut to the release skill (task 043).

## Files

- Create: `commands/roblox-release.md`

## Steps

- [ ] **1. Create `commands/roblox-release.md`**

```markdown
---
name: roblox-release
description: Tag a new semver release for a Roblox project. Updates CHANGELOG, creates git tag, triggers the project's release/publish workflow (Wally publish for libraries, release workflow for games).
arguments:
  - name: bump
    description: Version bump. One of "patch", "minor", "major", or explicit "vX.Y.Z".
    required: true
---

# /roblox-release

Tags a new version and lets the project's GitHub Actions workflow do the publishing.

## What happens

1. Agent invokes `release-roblox-project` skill.
2. Reads current version from `wally.toml` (or `CHANGELOG.md`).
3. Computes next version from `{{arguments.bump}}`.
4. Updates `wally.toml` version.
5. Moves `[Unreleased]` section in `CHANGELOG.md` under the new version heading with today's date.
6. Commits the version bump.
7. Tags `vX.Y.Z` and pushes the tag.
8. Watches the CI release workflow and reports status.

## Usage

```
/roblox-release patch      # 0.1.2 → 0.1.3
/roblox-release minor      # 0.1.2 → 0.2.0
/roblox-release major      # 0.1.2 → 1.0.0
/roblox-release v1.2.3     # explicit version
```

## Preconditions

- Working tree clean (no uncommitted changes).
- On `main` branch.
- CI green on the current commit.
- Maintainer has push permission.

## Agent instructions

Read `skills/release-roblox-project/SKILL.md` and follow its steps. Refuse to proceed if preconditions fail.
```

## Verification

File exists.

## Commit

```bash
git add commands/roblox-release.md
git commit -m "feat(command): add /roblox-release slash command"
```
