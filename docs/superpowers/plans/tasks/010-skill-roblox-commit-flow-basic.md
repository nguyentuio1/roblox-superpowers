# Task 010: Skill `roblox-commit-flow` (basic)

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001, 006, 009
**Blocks:** 013, 042

## Goal

Basic commit flow: Conventional Commit message composition, `git add` / `git commit`, `git push`, and stub PR body built from the security report. Full compliance-artifact builder is task 045; here we ship the basic path.

## Files

- Create: `skills/roblox-commit-flow/SKILL.md`
- Create: `skills/roblox-commit-flow/AGENTS.md`
- Create: `skills/roblox-commit-flow/GEMINI.md`
- Create: `skills/roblox-commit-flow/scripts/compose-commit.luau`
- Create: `skills/roblox-commit-flow/scripts/build-pr-body.luau`
- Create: `tests/fixtures/roblox-commit-flow-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/roblox-commit-flow-basic.json`:

```json
{
  "skill": "roblox-commit-flow",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "roblox-commit-flow" }
}
```

- [ ] **2. Verify RED**

```bash
lune run tests/run-all.luau
```

Expected: new FAIL for `roblox-commit-flow`.

- [ ] **3. Create `skills/roblox-commit-flow/scripts/compose-commit.luau`**

```lua
--!strict
-- Compose a Conventional Commits message from type, scope, subject, body, footer.
local process = require("@lune/process")

local types = { "feat", "fix", "chore", "docs", "test", "refactor", "perf", "ci", "build", "style", "revert" }

local args = process.args
if #args < 3 then
    print("usage: lune run compose-commit.luau <type> <scope> <subject> [body]")
    process.exit(2)
end

local t, scope, subject = args[1], args[2], args[3]
local body = args[4]

local validType = false
for _, v in types do if v == t then validType = true break end end
if not validType then
    print(`invalid type: {t}. Allowed: {table.concat(types, ", ")}`)
    process.exit(2)
end
if #subject > 72 then
    print(`subject line > 72 chars ({#subject}). Shorten it.`)
    process.exit(2)
end
if subject:match("%.$") then
    print("subject must not end with a period.")
    process.exit(2)
end

local msg = if scope == "" or scope == "-"
    then `{t}: {subject}`
    else `{t}({scope}): {subject}`

if body and #body > 0 then
    msg ..= "\n\n" .. body
end

print(msg)
```

- [ ] **4. Create `skills/roblox-commit-flow/scripts/build-pr-body.luau`**

```lua
--!strict
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

local checkpointDir = ".roblox-superpowers/checkpoints/latest"

local function section(title: string, body: string): string
    return `<details><summary>{title}</summary>\n\n{body}\n\n</details>`
end

local parts = { "## Checkpoint log (auto-generated)" }

local securityPath = checkpointDir .. "/security.json"
if fs.isFile(securityPath) then
    local data = serde.decode("json", fs.readFile(securityPath))
    local lines = {}
    for _, c in data.checks do
        table.insert(lines, `- {c.tool}: {if c.passed then "PASS" else `FAIL ({c.violations} violations)`}`)
    end
    table.insert(parts, section("Security", table.concat(lines, "\n")))
end

local testsPath = checkpointDir .. "/tests.json"
if fs.isFile(testsPath) then
    local data = serde.decode("json", fs.readFile(testsPath))
    local lines = {
        `- Lune tests: {data.lune.passed}/{data.lune.total} passed`,
    }
    if data.studio then
        table.insert(lines, `- Studio-via-MCP tests: {data.studio.passed}/{data.studio.total} passed`)
    end
    table.insert(parts, section("Tests", table.concat(lines, "\n")))end

local visualPath = checkpointDir .. "/visual-tier.json"
if fs.isFile(visualPath) then
    local data = serde.decode("json", fs.readFile(visualPath))
    local lines = {
        `- Required: {tostring(data.required)}`,
    }
    if data.confirmation then
        table.insert(lines, `- Human verification: "{data.confirmation.note}" ({data.confirmation.timestamp}, {data.confirmation.by})`)
    end
    table.insert(parts, section("Visual tier", table.concat(lines, "\n")))
end

print(table.concat(parts, "\n\n"))
```

- [ ] **5. Create `skills/roblox-commit-flow/SKILL.md`**

```markdown
---
name: roblox-commit-flow
description: Commit and push Roblox work with Conventional Commits, build a compliance-artifact PR body from checkpoint logs, open a PR via gh. Invoke after security-check passes.
---

# roblox-commit-flow

## When to invoke

- After `roblox-security-check` reports `allPassed: true`.
- After any required `verifying-visual-tier` confirmation is recorded.
- Never before security-check passes. Never to bypass a `gitleaks` hit.

## Steps

### 1. Compose the commit message

```bash
lune run skills/roblox-commit-flow/scripts/compose-commit.luau \
    <type> <scope> "<subject>" "<optional body>"
```

Types: `feat`, `fix`, `chore`, `docs`, `test`, `refactor`, `perf`, `ci`, `build`, `style`, `revert`.

Subject must be ≤ 72 chars, no trailing period, imperative mood.

### 2. Stage specific files (never `git add -A`)

```bash
git add <exact paths you changed>
```

### 3. Commit

```bash
git commit -m "<composed message>"
```

Pre-commit hook (installed by scaffolding/adopt) runs lint, tests, gitleaks. If it fails, **fix the root cause**, re-stage, create a new commit. **Never `--no-verify`.**

### 4. Push

```bash
git push -u origin <branch>
```

### 5. Open PR

```bash
body=$(lune run skills/roblox-commit-flow/scripts/build-pr-body.luau)
gh pr create --title "<type>(<scope>): <subject>" --body "$body"
```

### 6. Dispatch code review (optional in basic flow; required in full orchestrator — task 042)

For basic v0.1, just print the PR URL and stop. Full `luau-code-reviewer` dispatch is wired in task 044.

## Failure modes

| Failure | Action |
|---|---|
| Pre-commit hook fails | Fix root cause. Re-stage. New commit. Never `--no-verify`. |
| Pre-push hook fails | Same: fix and push again. |
| gitleaks hit pre-push | **HARD STOP.** Rotate the secret. Rewrite history if necessary. Never force-push to shared branches without team sign-off. |
| `gh pr create` fails | Verify `gh auth status`; if logged in, check the remote URL matches a GitHub repo. |

## Do not

- Do not `--no-verify`.
- Do not `git add -A` or `git add .` (may stage secrets).
- Do not force-push to `main`.
- Do not open a PR without a pushed branch.
```

- [ ] **6. Create `AGENTS.md` and `GEMINI.md`**

Mirror SKILL.md body, frontmatter only differs.

- [ ] **7. Re-run harness**

```bash
lune run tests/run-all.luau
```

Expected: all structural scenarios PASS.

- [ ] **8. Unit-test `compose-commit.luau` manually**

```bash
lune run skills/roblox-commit-flow/scripts/compose-commit.luau feat tdd "add jest-lua config"
# Expected output: "feat(tdd): add jest-lua config"

lune run skills/roblox-commit-flow/scripts/compose-commit.luau feat - "add top-level config"
# Expected output: "feat: add top-level config"

lune run skills/roblox-commit-flow/scripts/compose-commit.luau bogus tdd "whatever"
# Expected: exit 2, "invalid type: bogus"

lune run skills/roblox-commit-flow/scripts/compose-commit.luau feat tdd "$(printf 'a%.0s' {1..80})"
# Expected: exit 2, "subject line > 72 chars"
```

## Verification

- Skill dir + 3 docs + 2 scripts exist.
- compose-commit returns valid Conventional-Commit string for happy path.
- compose-commit rejects invalid types, too-long subjects, trailing periods.
- Harness PASS.

## Commit

```bash
git add skills/roblox-commit-flow/ tests/fixtures/roblox-commit-flow-basic.json
git commit -m "feat(skill): add roblox-commit-flow basic (conventional commits + pr body stub)"
```
