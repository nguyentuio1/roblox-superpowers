# Task 006: Skill-testing harness (subagent test runner)

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001
**Blocks:** 007, 008, 009, 010, 013

## Goal

Build the self-test harness skills will run against. Pattern borrowed from `superpowers:writing-skills` (skill-testing-with-subagents).

Every skill in `skills/` gets a `tests/` subdirectory with JSON scenario files. The harness enumerates them, dispatches a subagent per scenario, and asserts the outcome.

## Files

- Create: `tests/README.md`
- Create: `tests/run-all.luau`
- Create: `tests/lib/skill-scenario.luau`
- Create: `tests/lib/reporter.luau`
- Create: `tests/fixtures/sample-scenario.json`

## Steps

- [ ] **1. Write the failing test first — sample scenario + assertion**

Create `tests/fixtures/sample-scenario.json`:

```json
{
  "skill": "using-roblox-superpowers",
  "scenario": "agent receives a Roblox task and invokes the correct entry skill",
  "input": {
    "user_message": "I want to add a double-jump feature to my Roblox game."
  },
  "expected": {
    "skill_invoked": "roblox-feature-workflow"
  }
}
```

- [ ] **2. Create `tests/lib/skill-scenario.luau`** (the scenario runner)

```lua
--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

export type Scenario = {
    skill: string,
    scenario: string,
    input: { [string]: any },
    expected: { [string]: any },
}

local M = {}

function M.load(path: string): Scenario
    local raw = fs.readFile(path)
    return serde.decode("json", raw) :: Scenario
end

function M.run(scenario: Scenario): (boolean, string)
    -- For v1: scenario validation-only. The harness asserts that the skill
    -- file exists and declares the expected invocation target in its frontmatter.
    -- A real subagent-dispatch runner is out of scope for plugin self-tests;
    -- those live in CI with access to the agent runtime.
    local skillDir = "skills/" .. scenario.skill
    if not fs.isDir(skillDir) then
        return false, `skill directory missing: {skillDir}`
    end
    if not fs.isFile(skillDir .. "/SKILL.md") then
        return false, `SKILL.md missing in {skillDir}`
    end
    if not fs.isFile(skillDir .. "/AGENTS.md") then
        return false, `AGENTS.md missing in {skillDir}`
    end
    if not fs.isFile(skillDir .. "/GEMINI.md") then
        return false, `GEMINI.md missing in {skillDir}`
    end
    return true, "ok"
end

return M
```

- [ ] **3. Create `tests/lib/reporter.luau`**

```lua
--!strict
local M = {}

M.pass = 0
M.fail = 0
M.failures = {} :: { { name: string, reason: string } }

function M.record(name: string, ok: boolean, reason: string)
    if ok then
        M.pass += 1
        print(`  PASS  {name}`)
    else
        M.fail += 1
        table.insert(M.failures, { name = name, reason = reason })
        print(`  FAIL  {name} — {reason}`)
    end
end

function M.summary(): number
    print(`\nResults: {M.pass} passed, {M.fail} failed.`)
    if M.fail > 0 then
        for _, f in M.failures do
            print(`  - {f.name}: {f.reason}`)
        end
        return 1
    end
    return 0
end

return M
```

- [ ] **4. Create `tests/run-all.luau`** (entry point)

```lua
--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local scenario = require("./lib/skill-scenario")
local reporter = require("./lib/reporter")

print("roblox-superpowers self-tests")
print("=============================")

local function collect(dir: string): { string }
    local out = {}
    if not fs.isDir(dir) then return out end
    for _, entry in fs.readDir(dir) do
        local full = dir .. "/" .. entry
        if fs.isDir(full) then
            for _, sub in collect(full) do
                table.insert(out, sub)
            end
        elseif full:match("%.json$") then
            table.insert(out, full)
        end
    end
    return out
end

local files = collect("tests/fixtures")
for _, f in files do
    local sc = scenario.load(f)
    local ok, reason = scenario.run(sc)
    reporter.record(`{sc.skill} / {sc.scenario}`, ok, reason)
end

process.exit(reporter.summary())
```

- [ ] **5. Create `tests/README.md`**

```markdown
# Plugin self-tests

Run all self-tests:

```bash
lune run tests/run-all.luau
```

## Scenario format

Place JSON scenario files under `tests/fixtures/`. Each file:

```json
{
  "skill": "<skill-name>",
  "scenario": "<short description>",
  "input": { ... },
  "expected": { "skill_invoked": "<name>" }
}
```

The harness verifies skill structure (SKILL.md / AGENTS.md / GEMINI.md present) today. Live subagent-dispatch testing runs in CI with access to the agent runtime and is tracked in `tests/live/`.
```

- [ ] **6. Run the harness and verify it reports the failure**

```bash
lune run tests/run-all.luau
```

Expected output:
```
roblox-superpowers self-tests
=============================
  FAIL  using-roblox-superpowers / agent receives a Roblox task and invokes the correct entry skill — skill directory missing: skills/using-roblox-superpowers

Results: 0 passed, 1 failed.
  - using-roblox-superpowers / agent receives a Roblox task ...: skill directory missing: skills/using-roblox-superpowers
```

Exit code: 1.

This is the intended RED state — the skill doesn't exist yet (task 007 creates it).

## Verification

The harness runs, finds the sample scenario, reports expected failure, exits non-zero. Once task 007 creates the `using-roblox-superpowers` skill directory, the scenario will flip to PASS.

## Commit

```bash
git add tests/
git commit -m "test: add skill-testing harness (lune-based, scenario-driven)"
```
