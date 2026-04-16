# Task 048: Integrate with superpowers sub-skills (graceful degradation)

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 042
**Blocks:** 049

## Goal

Finalize how roblox-superpowers invokes superpowers sub-skills, and how it degrades when superpowers isn't installed. Verify each integration point works both ways.

## Files

- Modify: `skills/luau-tdd/SKILL.md` + `AGENTS.md` + `GEMINI.md` — explicit superpowers TDD invocation
- Modify: `skills/roblox-commit-flow/SKILL.md` + AGENTS/GEMINI — explicit superpowers finishing-branch + review invocation
- Modify: `skills/roblox-feature-workflow/SKILL.md` + AGENTS/GEMINI — explicit brainstorming invocation for ambiguous requests
- Create: `scripts/check-superpowers.luau`
- Modify: `hooks/session-start/detect-roblox.sh` + `.cmd` — also report superpowers-installed status

## Steps

- [ ] **1. `scripts/check-superpowers.luau`** — detection helper

```lua
--!strict
--[[
    Check if the superpowers plugin is installed and reachable. Prints
    "installed" / "missing" to stdout; exits 0 either way.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

-- Heuristic: Claude Code caches installed plugins under
-- ~/.claude/plugins/cache/claude-plugins-official/superpowers/<version>/
local home = process.env.HOME or process.env.USERPROFILE or ""
local cache = home .. "/.claude/plugins/cache/claude-plugins-official/superpowers"
if fs.isDir(cache) then
    for _, entry in fs.readDir(cache) do
        if fs.isDir(cache .. "/" .. entry) and fs.isFile(cache .. "/" .. entry .. "/package.json") then
            print("installed")
            print(entry)
            process.exit(0)
        end
    end
end

print("missing")
process.exit(0)
```

- [ ] **2. Update `skills/luau-tdd/SKILL.md`** at the top:

```markdown
## Superpowers integration

This skill invokes `superpowers:test-driven-development` for the TDD discipline layer (RED → GREEN → REFACTOR with mandatory RED verification). If superpowers is installed:

1. Read `superpowers:test-driven-development` SKILL.md and follow its discipline verbatim.
2. Use *this* skill's Luau/Jest/Lune-specific commands where it says "run tests".

If superpowers is NOT installed:
- Proceed with the same discipline using only this skill's content.
- Print once per run: "Install superpowers for the full TDD rigor (https://github.com/obra/superpowers)."
```

Mirror into AGENTS.md and GEMINI.md.

- [ ] **3. Update `skills/roblox-commit-flow/SKILL.md`** — under the PR section:

```markdown
## Superpowers integration for commit/review

If superpowers is installed:
- **Before push**: invoke `superpowers:finishing-a-development-branch` to verify the branch is ready (tests pass, no uncommitted changes, CHANGELOG updated).
- **After push**: invoke `superpowers:requesting-code-review` in addition to dispatching `luau-code-reviewer`.

If superpowers is NOT installed:
- Skip those invocations.
- The basic commit-flow logic covers the essential checks.
- Print once: "Install superpowers for stricter branch-finishing discipline."
```

Mirror into AGENTS.md and GEMINI.md.

- [ ] **4. Update `skills/roblox-feature-workflow/SKILL.md`** — step [3]:

```markdown
  [3] Propose approach
       - If the feature description is unambiguous (e.g., "fix typo in Main.luau"), proceed directly.
       - If ambiguous or complex (e.g., "rework the inventory system"), invoke
         `superpowers:brainstorming` to explore requirements and produce a design.
         → Only proceed past step [3] once design is approved by user.
       - If superpowers missing, just ask 2-3 clarifying questions before continuing.
```

Mirror into AGENTS.md and GEMINI.md.

- [ ] **5. Update `hooks/session-start/detect-roblox.sh`** — append a third line:

```bash
# Check superpowers install status
sp_status="missing"
if [ -d "$HOME/.claude/plugins/cache/claude-plugins-official/superpowers" ]; then
    sp_status="installed"
fi

echo "superpowers: $sp_status (install for full TDD/branch-finishing discipline)"
```

Mirror into `detect-roblox.cmd`.

- [ ] **6. Live-test `check-superpowers.luau`**

```bash
lune run scripts/check-superpowers.luau
```

Expected: either `installed\n<version>` or `missing`, exit 0.

## Verification

- Detection helper runs.
- All three skill docs reference superpowers integration explicitly.
- Session-start hook reports superpowers status.

## Commit

```bash
git add scripts/check-superpowers.luau skills/luau-tdd/ skills/roblox-commit-flow/ skills/roblox-feature-workflow/ hooks/session-start/
git commit -m "feat: integrate superpowers sub-skills (TDD, branch-finishing, review, brainstorming) with graceful degradation"
```
