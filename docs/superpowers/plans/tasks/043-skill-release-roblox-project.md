# Task 043: Skill `release-roblox-project`

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 024
**Blocks:** 041, 049

## Goal

Release workflow — bump version, update CHANGELOG, tag, push tag, let the project's GitHub Actions do the publish (Wally for libraries, release build for games).

## Files

- Create: `skills/release-roblox-project/SKILL.md`
- Create: `skills/release-roblox-project/AGENTS.md`
- Create: `skills/release-roblox-project/GEMINI.md`
- Create: `skills/release-roblox-project/scripts/bump-version.luau`
- Create: `tests/fixtures/release-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/release-basic.json`:

```json
{
  "skill": "release-roblox-project",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "release-roblox-project" }
}
```

- [ ] **2. `skills/release-roblox-project/scripts/bump-version.luau`**

```lua
--!strict
--[[
    Bump version in wally.toml + move [Unreleased] section in CHANGELOG.md under
    the new version heading with today's date.

    Usage:
      lune run bump-version.luau <patch|minor|major|vX.Y.Z>

    Prints the new version to stdout.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local arg = process.args[1]
if not arg then
    print("usage: lune run bump-version.luau <patch|minor|major|vX.Y.Z>")
    process.exit(2)
end

-- Read current version from wally.toml
local wally = fs.readFile("wally.toml")
local current = wally:match('version%s*=%s*"([^"]+)"')
if not current then
    print("could not find version in wally.toml")
    process.exit(1)
end

local function parse(v: string): (number, number, number)
    local M, m, p = v:match("^(%d+)%.(%d+)%.(%d+)$")
    return tonumber(M) or 0, tonumber(m) or 0, tonumber(p) or 0
end

local newVersion: string
if arg == "patch" then
    local M, m, p = parse(current)
    newVersion = `{M}.{m}.{p + 1}`
elseif arg == "minor" then
    local M, m = parse(current)
    newVersion = `{M}.{m + 1}.0`
elseif arg == "major" then
    local M = parse(current)
    newVersion = `{M + 1}.0.0`
elseif arg:match("^v?%d+%.%d+%.%d+$") then
    newVersion = arg:gsub("^v", "")
else
    print(`invalid bump: {arg}`)
    process.exit(2)
end

-- Update wally.toml
local newWally = wally:gsub(
    '(version%s*=%s*")[^"]+(")',
    "%1" .. newVersion .. "%2",
    1
)
fs.writeFile("wally.toml", newWally)

-- Update CHANGELOG.md
local today = os.date("%Y-%m-%d")
local changelog = fs.readFile("CHANGELOG.md")
local replaced = changelog:gsub(
    "## %[Unreleased%]",
    `## [Unreleased]\n\n## [{newVersion}] - {today}`,
    1
)
if replaced == changelog then
    print("WARN: [Unreleased] section not found in CHANGELOG.md — version bumped in wally.toml only")
else
    fs.writeFile("CHANGELOG.md", replaced)
end

print(newVersion)
```

- [ ] **3. `skills/release-roblox-project/SKILL.md`**

```markdown
---
name: release-roblox-project
description: Release workflow for a Roblox library or game — bump semver, update CHANGELOG, git tag and push, let CI publish. Gated on clean working tree + green CI.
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
```

- [ ] **4. Create `AGENTS.md`, `GEMINI.md`** — mirror SKILL.md body.

- [ ] **5. Unit-test the bump script**

```bash
temp=$(mktemp -d)
cd "$temp"
cat > wally.toml <<EOF
[package]
name = "test/pkg"
version = "0.1.2"
EOF
cat > CHANGELOG.md <<'EOF'
# Changelog

## [Unreleased]
### Added
- stuff
EOF

newver=$(lune run "$OLDPWD/skills/release-roblox-project/scripts/bump-version.luau" patch)
test "$newver" = "0.1.3" || { echo "expected 0.1.3, got $newver"; exit 1; }
grep -q '## \[0.1.3\]' CHANGELOG.md || { echo "CHANGELOG not updated"; exit 1; }
echo "OK  patch bump"

newver=$(lune run "$OLDPWD/skills/release-roblox-project/scripts/bump-version.luau" minor)
test "$newver" = "0.2.0" || { echo "expected 0.2.0, got $newver"; exit 1; }
echo "OK  minor bump"

newver=$(lune run "$OLDPWD/skills/release-roblox-project/scripts/bump-version.luau" major)
test "$newver" = "1.0.0" || { echo "expected 1.0.0, got $newver"; exit 1; }
echo "OK  major bump"

newver=$(lune run "$OLDPWD/skills/release-roblox-project/scripts/bump-version.luau" v2.5.7)
test "$newver" = "2.5.7" || { echo "expected 2.5.7, got $newver"; exit 1; }
echo "OK  explicit version"

cd -
rm -rf "$temp"
```

Expected: all four OK lines.

- [ ] **6. Re-run harness**

```bash
lune run tests/run-all.luau
```

## Verification

- Skill dir + 3 docs + bump script exist.
- bump-version passes all four test cases.
- Harness passes.

## Commit

```bash
git add skills/release-roblox-project/ tests/fixtures/release-basic.json
git commit -m "feat(skill): add release-roblox-project (semver bump + changelog + tag)"
```
