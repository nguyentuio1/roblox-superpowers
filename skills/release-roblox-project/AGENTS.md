---
name: release-roblox-project
description: Agent-neutral — release workflow for a Roblox library or game — bump semver, update CHANGELOG, git tag and push, let CI publish. Gated on clean working tree + green CI.
---

# release-roblox-project

## When to invoke

- `/roblox-release <bump>` slash command.
- User asks to "publish", "release", "tag v1.2.3".

## Preconditions (agent MUST verify before proceeding)

```bash
# Working tree clean
test -z "$(git status --porcelain)" || { echo "working tree dirty"; exit 1; }

# On main branch
test "$(git rev-parse --abbrev-ref HEAD)" = "main" || { echo "not on main"; exit 1; }

# Up to date with origin
git fetch origin main
local_sha=$(git rev-parse HEAD)
origin_sha=$(git rev-parse origin/main)
test "$local_sha" = "$origin_sha" || { echo "behind origin/main"; exit 1; }

# CI green on current commit (GitHub)
if command -v gh >/dev/null; then
    gh pr checks "$local_sha" 2>/dev/null  # informational; on a commit, check via run list
    gh api "/repos/:owner/:repo/commits/$local_sha/check-runs" --jq '.check_runs[] | select(.conclusion != "success") | .name' \
        | tee /tmp/failed-checks
    test ! -s /tmp/failed-checks || { echo "CI not green"; exit 1; }
fi
```

If any precondition fails, STOP. Do not proceed.

## Steps

### 1. Confirm release plan with user

Show:
- Current version: (from wally.toml)
- New version: (computed from bump arg)
- CHANGELOG diff for `[Unreleased]` → new version

Ask: "Tag and push release?"

### 2. Bump version + update CHANGELOG

```bash
newver=$(lune run skills/release-roblox-project/scripts/bump-version.luau patch)
# newver is like "0.1.3"
```

### 3. Commit the version bump

```bash
git add wally.toml CHANGELOG.md
git commit -m "chore(release): v${newver}"
```

### 4. Tag and push

```bash
git tag -a "v${newver}" -m "Release v${newver}"
git push origin main --follow-tags
```

### 5. Watch CI release workflow

```bash
gh run watch --exit-status
```

### 6. Report release URL

```bash
gh release view "v${newver}" --json url --jq .url
```

## Failure modes

- Working tree dirty → commit or stash first.
- Behind origin → pull/rebase first.
- CI not green on current commit → fix and re-release.
- `wally publish` fails (libraries) → check WALLY_TOKEN secret and wally.toml name uniqueness.
- Tag already exists → choose a different version or delete the tag (maintainer decision).

## Do not

- Force-push the tag or main.
- Bypass CI with `--ignore-checks`.
- Release from a non-main branch.
- Release with a dirty working tree.
