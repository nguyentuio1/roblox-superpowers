# Task 012: `hooks/session-start` detector

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001
**Blocks:** 013

## Goal

Session-start hook that detects a Roblox project and prints a one-line notice + MCP connection status. Pattern mirrors superpowers' `hooks/session-start/`.

## Files

- Create: `hooks/session-start/detect-roblox.sh`
- Create: `hooks/session-start/detect-roblox.cmd`
- Modify: `hooks/hooks.json`
- Create: `tests/fixtures/session-start-no-project.json`
- Create: `tests/fixtures/session-start-with-project.json`

## Steps

- [ ] **1. Write failing test fixtures**

`tests/fixtures/session-start-no-project.json`:

```json
{
  "skill": "hooks-session-start",
  "scenario": "prints nothing when not in a Roblox project",
  "input": { "cwd": "tests/fixtures/empty-cwd" },
  "expected": { "exit_code": 0, "stdout_contains": "" }
}
```

`tests/fixtures/session-start-with-project.json`:

```json
{
  "skill": "hooks-session-start",
  "scenario": "prints notice when default.project.json exists",
  "input": { "cwd": "tests/fixtures/roblox-cwd" },
  "expected": { "exit_code": 0, "stdout_contains": "Roblox project detected" }
}
```

Create the two fixture directories:

```bash
mkdir -p tests/fixtures/empty-cwd
mkdir -p tests/fixtures/roblox-cwd
echo '{"name":"fake","tree":{"$className":"DataModel"}}' > tests/fixtures/roblox-cwd/default.project.json
```

- [ ] **2. Extend `tests/run-all.luau` to run shell-hook scenarios**

Add to the bottom of the existing `tests/run-all.luau` (before `process.exit(...)`):

```lua
-- Shell-hook scenarios: skill == "hooks-session-start"
local function runHook(cwd: string): (number, string)
    local r = process.spawn("bash", { "hooks/session-start/detect-roblox.sh" }, { cwd = cwd })
    return (if r.ok then 0 else 1), r.stdout
end

local hookFixtures = {
    "tests/fixtures/session-start-no-project.json",
    "tests/fixtures/session-start-with-project.json",
}
for _, f in hookFixtures do
    if fs.isFile(f) then
        local sc = serde.decode("json", fs.readFile(f))
        local code, out = runHook(sc.input.cwd)
        local expectedContains = sc.expected.stdout_contains or ""
        local passed = code == sc.expected.exit_code
            and (expectedContains == "" or out:find(expectedContains, 1, true) ~= nil)
        local reason = if passed then "ok"
            else `exit {code}, stdout: {out}`
        reporter.record(`{sc.skill} / {sc.scenario}`, passed, reason)
    end
end
```

*(Implementer: also add `local serde = require("@lune/serde")` near top if not present.)*

- [ ] **3. Verify RED**

```bash
lune run tests/run-all.luau
```

Expected: FAILs because `hooks/session-start/detect-roblox.sh` doesn't exist.

- [ ] **4. Create `hooks/session-start/detect-roblox.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

# Exit silently if not a Roblox project
if [ ! -f "default.project.json" ] && [ ! -f "wally.toml" ]; then
    exit 0
fi

# Print the one-line notice
mcp_status="unknown"
if command -v curl >/dev/null 2>&1; then
    # robloxstudio-mcp default port; adjust if the user's config differs
    if curl -sf -o /dev/null --max-time 1 "http://127.0.0.1:44755/ping" 2>/dev/null; then
        mcp_status="connected"
    else
        mcp_status="disconnected"
    fi
fi

echo "Roblox project detected — use /roblox-feature or the roblox-feature-workflow skill. MCP: $mcp_status."
echo "Remember: classify tier (1 pure / 2 service / 3 visual). Tier 3 requires human playtest confirmation."
```

Make it executable:

```bash
chmod +x hooks/session-start/detect-roblox.sh
```

- [ ] **5. Create `hooks/session-start/detect-roblox.cmd`** (Windows equivalent)

```cmd
@echo off
if not exist "default.project.json" if not exist "wally.toml" exit /b 0

set mcp_status=unknown
where curl >nul 2>&1 && (
    curl -sf -o NUL --max-time 1 "http://127.0.0.1:44755/ping" >nul 2>&1 && (
        set mcp_status=connected
    ) || (
        set mcp_status=disconnected
    )
)

echo Roblox project detected — use /roblox-feature or the roblox-feature-workflow skill. MCP: %mcp_status%.
echo Remember: classify tier (1 pure / 2 service / 3 visual). Tier 3 requires human playtest confirmation.
```

- [ ] **6. Update `hooks/hooks.json`**

```json
{
  "hooks": [
    {
      "event": "session-start",
      "command": {
        "bash": "hooks/session-start/detect-roblox.sh",
        "windows": "hooks/session-start/detect-roblox.cmd"
      }
    }
  ]
}
```

Validate:

```bash
node -e "JSON.parse(require('fs').readFileSync('hooks/hooks.json','utf8')); console.log('OK')"
```

- [ ] **7. Verify GREEN**

```bash
lune run tests/run-all.luau
```

Expected: both session-start scenarios PASS.

- [ ] **8. Manual check** — run the script in both conditions

```bash
(cd tests/fixtures/empty-cwd && bash ../../../hooks/session-start/detect-roblox.sh)
# Expected: no output, exit 0

(cd tests/fixtures/roblox-cwd && bash ../../../hooks/session-start/detect-roblox.sh)
# Expected: two-line "Roblox project detected ..." message, exit 0
```

## Verification

- Both shell scripts exist and are executable.
- `hooks.json` updated and parses.
- Harness PASS on both fixture scenarios.
- Manual runs produce expected output.

## Commit

```bash
git add hooks/session-start/ hooks/hooks.json tests/fixtures/session-start-*.json tests/fixtures/empty-cwd/ tests/fixtures/roblox-cwd/ tests/run-all.luau
git commit -m "feat(hooks): add session-start detector for Roblox projects with MCP status"
```
