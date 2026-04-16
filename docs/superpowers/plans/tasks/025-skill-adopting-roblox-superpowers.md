# Task 025: Skill `adopting-roblox-superpowers`

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 015, 016, 017, 018, 019, 020, 021, 022, 023
**Blocks:** 027, 028, 040, 042

## Goal

Retrofit an existing Roblox project with roblox-superpowers' team-grade baseline — idempotent, non-destructive, shows a diff preview before applying.

Big teams don't greenfield; they adopt. This is the skill that makes the plugin adoptable.

## Files

- Create: `skills/adopting-roblox-superpowers/SKILL.md`
- Create: `skills/adopting-roblox-superpowers/AGENTS.md`
- Create: `skills/adopting-roblox-superpowers/GEMINI.md`
- Create: `skills/adopting-roblox-superpowers/scripts/adopt.luau`
- Create: `tests/fixtures/adopt-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/adopt-basic.json`:

```json
{
  "skill": "adopting-roblox-superpowers",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "adopting-roblox-superpowers" }
}
```

- [ ] **2. Verify RED**

```bash
lune run tests/run-all.luau
```

- [ ] **3. Create `skills/adopting-roblox-superpowers/scripts/adopt.luau`**

```lua
--!strict
--[[
    Non-destructive retrofit of roblox-superpowers into an existing Roblox project.
    Detects existing setup, lists what's missing, prints a diff, and applies
    only the missing pieces. Idempotent — running twice is a no-op.

    Usage:
      lune run adopt.luau <target-dir> <vars-json> [--apply]

    Without --apply: dry-run. Prints what would change.
    With    --apply: writes the changes.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local args = process.args
if #args < 2 then
    print("usage: lune run adopt.luau <target-dir> <vars-json> [--apply]")
    process.exit(2)
end

local target = args[1]
local vars = serde.decode("json", args[2]) :: { [string]: string }
local apply = table.find(args, "--apply") ~= nil

if not fs.isDir(target) then
    print(`target does not exist: {target}`)
    process.exit(1)
end

-- Classify the existing project
local function detectKind(): string
    if fs.isFile(target .. "/default.project.json") then
        local raw = fs.readFile(target .. "/default.project.json")
        local ok, data = pcall(serde.decode, "json", raw)
        if ok and data.tree and data.tree.ReplicatedStorage
            and data.tree.ReplicatedStorage[data.name or vars.PROJECT_NAME]
            and not data.tree.ServerScriptService then
            return "library"
        end
    end
    return "game"  -- default assumption
end

local kind = vars.KIND or detectKind()
local pluginRoot = process.env.ROBLOX_SUPERPOWERS_ROOT or process.cwd
local src = pluginRoot .. "/templates/" .. kind

local function substitute(s: string): string
    for k, v in vars do
        s = s:gsub("{{" .. k .. "}}", (v:gsub("%%", "%%%%")))
    end
    return s
end

local function scan(from: string, to: string, actions: { { op: string, path: string, reason: string } })
    for _, e in fs.readDir(from) do
        local f = from .. "/" .. e
        local t = to .. "/" .. e
        if fs.isDir(f) then
            if not fs.isDir(t) then
                table.insert(actions, { op = "mkdir", path = t, reason = "missing directory" })
            end
            scan(f, t, actions)
        else
            if not fs.isFile(t) then
                table.insert(actions, { op = "create", path = t, reason = "missing" })
            else
                -- File exists. Don't overwrite. Just note it.
                table.insert(actions, { op = "skip", path = t, reason = "already exists" })
            end
        end
    end
end

local actions = {}
scan(src, target, actions)

-- Summary
local created, skipped, mkdirs = 0, 0, 0
for _, a in actions do
    if a.op == "create" then created += 1
    elseif a.op == "skip" then skipped += 1
    elseif a.op == "mkdir" then mkdirs += 1 end
end

print(`Adoption plan for {target} (detected as {kind}):`)
print(`  {mkdirs} directories to create`)
print(`  {created} files to create`)
print(`  {skipped} files already exist (will be left untouched)`)
print("")

if not apply then
    print("Files to create:")
    for _, a in actions do
        if a.op == "create" then print(`  + {a.path}`) end
    end
    print("")
    print("Dry-run only. Re-run with --apply to make changes.")
    process.exit(0)
end

-- Apply
for _, a in actions do
    if a.op == "mkdir" then
        fs.writeDir(a.path)
    elseif a.op == "create" then
        local srcPath = src .. a.path:sub(#target + 1)
        local content = fs.readFile(srcPath)
        fs.writeFile(a.path, substitute(content))
    end
end

-- Stamp rule-pack version (create, don't overwrite)
if not fs.isFile(target .. "/.roblox-superpowers/rule-pack-version") then
    fs.writeDir(target .. "/.roblox-superpowers")
    fs.writeFile(target .. "/.roblox-superpowers/rule-pack-version", "1.0.0\n")
end

print(`Applied {created + mkdirs} changes. {skipped} existing files left untouched.`)
```

- [ ] **4. Create `skills/adopting-roblox-superpowers/SKILL.md`**

```markdown
---
name: adopting-roblox-superpowers
description: Non-destructively retrofit roblox-superpowers onto an existing Roblox project. Idempotent — missing pieces added, existing files left alone. Dry-run by default.
---

# adopting-roblox-superpowers

## When to invoke

- User says "add roblox-superpowers to my existing project".
- `/roblox-adopt` slash command.
- First step of `/roblox-feature` when `default.project.json` exists but plugin artifacts are missing.

## Steps

### 1. Detect project type

Automatically classifies as `game` or `library` based on the existing `default.project.json` structure. Ask the user if uncertain.

### 2. Gather vars

Same inputs as scaffolding, except `PROJECT_NAME` and `WALLY_SCOPE` may be inferable from `wally.toml` if present.

### 3. Dry-run

```bash
vars='{"PROJECT_NAME":"<name>","WALLY_SCOPE":"<scope>",...}'
lune run skills/adopting-roblox-superpowers/scripts/adopt.luau /path/to/existing "$vars"
```

Output lists every file that WOULD be created. Show this to the user.

### 4. Ask for confirmation

Prompt the user: "Apply these changes?"

### 5. Apply

```bash
lune run skills/adopting-roblox-superpowers/scripts/adopt.luau /path/to/existing "$vars" --apply
```

### 6. Commit the retrofit

```bash
cd /path/to/existing
git add -A   # OK here: user reviewed the diff
git commit -m "chore: adopt roblox-superpowers workflow baseline"
```

### 7. Guide follow-ups

- Install pre-commit/pre-push hooks: `cp hooks/pre-commit .git/hooks/ && chmod +x .git/hooks/pre-commit` (details in task 032/033 templates once installed).
- Configure branch protection on GitHub per `docs/branch-protection.md`.
- Run `selene src` and `stylua --check src` — expect violations in existing code. Fix incrementally, tracked in issues.

## Idempotency guarantee

Running `adopt.luau` twice with no changes between runs MUST be a no-op on disk (no file content changes, no new files). Task 027 tests this.

## Do not

- Do not overwrite files that exist.
- Do not run with `--apply` before showing the dry-run diff to the user.
- Do not `git add -A` before the user has reviewed the adoption diff.
```

- [ ] **5. Create `AGENTS.md` and `GEMINI.md`** — mirror SKILL.md body.

- [ ] **6. Verify harness pass**

```bash
lune run tests/run-all.luau
```

Expected: `adopting-roblox-superpowers / skill structure exists — PASS`.

## Verification

- Skill dir + 3 docs + script exist.
- Harness PASS.
- Idempotency tested in task 027.

## Commit

```bash
git add skills/adopting-roblox-superpowers/ tests/fixtures/adopt-basic.json
git commit -m "feat(skill): add adopting-roblox-superpowers (non-destructive retrofit)"
```
