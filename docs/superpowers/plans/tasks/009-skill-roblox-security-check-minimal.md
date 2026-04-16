# Task 009: Skill `roblox-security-check` (minimal)

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001, 006
**Blocks:** 013, 014, 035

## Goal

Minimal security check skill — runs Selene, StyLua `--check`, gitleaks, and strict-Luau annotation check. Produces a structured JSON report. The custom Roblox Selene rule pack is deferred to task 014.

## Files

- Create: `skills/roblox-security-check/SKILL.md`
- Create: `skills/roblox-security-check/AGENTS.md`
- Create: `skills/roblox-security-check/GEMINI.md`
- Create: `skills/roblox-security-check/scripts/run.luau`
- Create: `tests/fixtures/roblox-security-check-basic.json`
- Create: `tests/fixtures/sample-project/` (a tiny sample for self-tests)

## Steps

- [ ] **1. Failing test: scenario fixture**

`tests/fixtures/roblox-security-check-basic.json`:

```json
{
  "skill": "roblox-security-check",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "roblox-security-check" }
}
```

- [ ] **2. Verify RED**

```bash
lune run tests/run-all.luau
```

Expected: new FAIL for `roblox-security-check`.

- [ ] **3. Create `skills/roblox-security-check/scripts/run.luau`** — the orchestrator script

```lua
--!strict
local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

type CheckResult = {
    tool: string,
    passed: boolean,
    violations: number,
    output: string,
}

local function run(tool: string, args: { string }): CheckResult
    local r = process.spawn(tool, args, { stdio = "default" })
    return {
        tool = tool,
        passed = r.ok,
        violations = if r.ok then 0 else 1,
        output = r.stdout .. r.stderr,
    }
end

local function strictLuauScan(root: string): CheckResult
    local missing = {} :: { string }
    local function walk(dir: string)
        for _, e in fs.readDir(dir) do
            local p = dir .. "/" .. e
            if fs.isDir(p) then walk(p)
            elseif p:match("%.luau?$") then
                local src = fs.readFile(p)
                local firstLine = src:match("^[^\n]*") or ""
                if not firstLine:match("^%-%-!strict") then
                    table.insert(missing, p)
                end
            end
        end
    end
    if fs.isDir(root) then walk(root) end
    return {
        tool = "strict-luau-scan",
        passed = #missing == 0,
        violations = #missing,
        output = table.concat(missing, "\n"),
    }
end

local target = process.args[1] or "src"

local results = {
    run("selene", { target }),
    run("stylua", { "--check", target }),
    run("gitleaks", { "detect", "--no-banner", "--source=." }),
    strictLuauScan(target),
}

local report = { checks = results, allPassed = true }
for _, r in results do if not r.passed then report.allPassed = false end end

local outPath = ".roblox-superpowers/checkpoints/latest/security.json"
fs.writeDir(".roblox-superpowers/checkpoints/latest")
fs.writeFile(outPath, serde.encode("json", report, true))

print(`Security check: {if report.allPassed then "PASS" else "FAIL"} ({#results} tools ran)`)
for _, r in results do
    print(`  {r.tool}: {if r.passed then "PASS" else `FAIL ({r.violations} violations)`}`)
end
process.exit(if report.allPassed then 0 else 1)
```

- [ ] **4. Create `skills/roblox-security-check/SKILL.md`**

```markdown
---
name: roblox-security-check
description: Run lint + security checks on a Roblox project — Selene, StyLua --check, gitleaks, strict-Luau annotation scan. Emits JSON report to .roblox-superpowers/checkpoints/. Invoke before commit.
---

# roblox-security-check

## When to invoke

- After `luau-tdd` green-passes.
- Before `roblox-commit-flow`.
- On demand, when user asks "check security" or "lint".

## What it runs

| Tool | Purpose | Hard-stop on failure? |
|---|---|---|
| Selene | Lint (+ Roblox security rule pack once task 014 lands) | Yes |
| StyLua `--check` | Formatting | Yes (auto-fixable; suggest `stylua src/`) |
| gitleaks | Secret scan in working tree and staged diff | **Yes — hard stop, never push** |
| Strict-Luau scan | Every `.luau` / `.lua` under `src/` starts with `--!strict` | Yes |

## How to invoke

```bash
lune run skills/roblox-security-check/scripts/run.luau src
```

The script exits 0 on full pass, 1 on any failure, and writes a JSON report to `.roblox-superpowers/checkpoints/latest/security.json`.

## Interpreting results

- **Selene failures**: most are auto-fixable. Run `selene src/` to see them individually.
- **StyLua failures**: run `stylua src/` to auto-format.
- **gitleaks hit**: **STOP.** Do not push. Investigate what leaked; rotate the secret; rewrite git history (`git filter-repo`) if already committed; only then continue.
- **Strict-Luau missing**: prepend `--!strict` to the listed files.

## Report format

```json
{
  "allPassed": false,
  "checks": [
    { "tool": "selene", "passed": true, "violations": 0, "output": "" },
    { "tool": "stylua", "passed": false, "violations": 1, "output": "..." },
    { "tool": "gitleaks", "passed": true, "violations": 0, "output": "" },
    { "tool": "strict-luau-scan", "passed": true, "violations": 0, "output": "" }
  ]
}
```

Downstream skills (e.g., `roblox-commit-flow`) read this JSON and embed relevant sections into the PR body.
```

- [ ] **5. Create `AGENTS.md` and `GEMINI.md`**

Mirror SKILL.md body, frontmatter only differs:
- `AGENTS.md` → `description: Agent-neutral — lint + security checks on a Roblox project.`
- `GEMINI.md` → `description: Gemini CLI — lint + security checks on a Roblox project.`

- [ ] **6. Re-run harness — expect PASS**

```bash
lune run tests/run-all.luau
```

Expected: `roblox-security-check / skill structure exists — PASS`.

- [ ] **7. Live smoke test (if tools installed locally)**

Create a tiny `tests/fixtures/sample-project/src/bad.luau`:

```lua
-- intentionally missing --!strict to trigger scan
local function hello()
    return "hi"
end
return hello
```

Run:

```bash
cd tests/fixtures/sample-project
lune run ../../../skills/roblox-security-check/scripts/run.luau src
cd -
```

Expected: exit 1, report `strict-luau-scan` fails with 1 violation (src/bad.luau).

## Verification

- Skill directory + 3 docs + script exist.
- Harness passes the structure scenario.
- Live smoke test exits non-zero on a file missing `--!strict`.

## Commit

```bash
git add skills/roblox-security-check/ tests/fixtures/roblox-security-check-basic.json tests/fixtures/sample-project/
git commit -m "feat(skill): add minimal roblox-security-check (selene+stylua+gitleaks+strict-luau)"
```
