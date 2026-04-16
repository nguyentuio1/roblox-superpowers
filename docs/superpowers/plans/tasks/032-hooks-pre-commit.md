# Task 032: `hooks/pre-commit` template

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 014
**Blocks:** 037, 042

## Goal

Pre-commit hook that scaffolded/adopted projects install into `.git/hooks/`. Runs Selene, StyLua `--check`, gitleaks on staged changes, strict-Luau annotation check, Lune tests. Blocks commit on any failure.

## Files

- Create: `hooks/pre-commit`
- Create: `hooks/pre-commit.cmd`
- Create: `hooks/install-hooks.luau`
- Modify: `skills/scaffolding-roblox-project/scripts/scaffold.luau` (to install hooks post-materialize)
- Modify: `skills/adopting-roblox-superpowers/scripts/adopt.luau` (likewise, if missing)

## Steps

- [ ] **1. `hooks/pre-commit`** — bash version

```bash
#!/usr/bin/env bash
set -euo pipefail

# roblox-superpowers pre-commit hook.
# Blocks the commit if any of these fail. To bypass: --no-verify (AVOID — see CONTRIBUTING.md).

fail=0

echo "→ Selene..."
if command -v selene >/dev/null 2>&1; then
    selene src tests || fail=1
else
    echo "  WARN selene not installed (run rokit install)"
fi

echo "→ StyLua --check..."
if command -v stylua >/dev/null 2>&1; then
    stylua --check src tests || fail=1
else
    echo "  WARN stylua not installed"
fi

echo "→ gitleaks (staged only)..."
if command -v gitleaks >/dev/null 2>&1; then
    gitleaks protect --staged --redact || fail=1
else
    echo "  WARN gitleaks not installed"
fi

echo "→ strict-Luau scan (src/)..."
missing=$(find src -name '*.luau' -exec sh -c 'head -n1 "$1" | grep -q "^--!strict" || echo "$1"' _ {} \; 2>/dev/null || true)
if [ -n "${missing:-}" ]; then
    echo "  FAIL Files missing --!strict:"
    echo "$missing" | sed 's/^/    /'
    fail=1
fi

echo "→ Lune tests..."
if command -v lune >/dev/null 2>&1; then
    lune run tests/run-all.luau || fail=1
else
    echo "  WARN lune not installed"
fi

if [ $fail -ne 0 ]; then
    echo ""
    echo "❌ pre-commit failed. Fix the issues, git add, and commit again."
    echo "   DO NOT use --no-verify without team approval."
    exit 1
fi

echo "✅ pre-commit checks passed"
```

- [ ] **2. `hooks/pre-commit.cmd`** — Windows version

```cmd
@echo off
setlocal enabledelayedexpansion
set fail=0

echo ^-^> Selene...
where selene >nul 2>nul && (selene src tests || set fail=1) || echo   WARN selene not installed

echo ^-^> StyLua --check...
where stylua >nul 2>nul && (stylua --check src tests || set fail=1) || echo   WARN stylua not installed

echo ^-^> gitleaks (staged only)...
where gitleaks >nul 2>nul && (gitleaks protect --staged --redact || set fail=1) || echo   WARN gitleaks not installed

echo ^-^> strict-Luau scan...
for /r src %%f in (*.luau) do (
    set firstline=
    for /f "delims=" %%l in ('type "%%f" ^| more +0 ^| findstr /n "^" ^| findstr "^1:"') do set firstline=%%l
    echo !firstline! | findstr /c:"--!strict" >nul || (echo   FAIL %%f missing --!strict & set fail=1)
)

echo ^-^> Lune tests...
where lune >nul 2>nul && (lune run tests\run-all.luau || set fail=1) || echo   WARN lune not installed

if !fail! neq 0 (
    echo.
    echo [FAILED] pre-commit. Fix the issues, git add, and commit again.
    exit /b 1
)
echo [OK] pre-commit checks passed
```

- [ ] **3. `hooks/install-hooks.luau`** — installer that scaffolding/adopt invokes

```lua
--!strict
--[[
    Install pre-commit and pre-push hooks into a target project's .git/hooks/.
    Usage:
      lune run install-hooks.luau <project-dir>
    Cross-platform: copies appropriate script for current OS.
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local target = process.args[1]
if not target then
    print("usage: lune run install-hooks.luau <project-dir>")
    process.exit(2)
end

local gitHooks = target .. "/.git/hooks"
if not fs.isDir(gitHooks) then
    print(`{gitHooks} does not exist — run git init first`)
    process.exit(1)
end

local pluginRoot = process.env.ROBLOX_SUPERPOWERS_ROOT or process.cwd
local isWindows = process.os == "windows"

for _, name in { "pre-commit", "pre-push" } do
    local srcName = if isWindows then name .. ".cmd" else name
    local dstName = name  -- git always names it "pre-commit", "pre-push"
    local src = pluginRoot .. "/hooks/" .. srcName
    local dst = gitHooks .. "/" .. dstName
    if fs.isFile(src) then
        fs.copy(src, dst, true)
        if not isWindows then
            process.spawn("chmod", { "+x", dst })
        end
        print(`Installed {dstName}`)
    else
        print(`WARN: {src} not found — skipped`)
    end
end
```

- [ ] **4. Update `scaffold.luau`** (from task 024) — add after the materialize step:

```lua
-- Install git hooks if .git exists
if fs.isDir(target .. "/.git") then
    local r = process.spawn("lune", { "run", pluginRoot .. "/hooks/install-hooks.luau", target })
    if not r.ok then
        print("WARN: git hooks install failed; run hooks/install-hooks.luau manually later")
    end
end
```

Similar addition in `adopt.luau`.

- [ ] **5. Verify hook runs**

Create a tiny project to test:

```bash
temp=$(mktemp -d)
cp hooks/pre-commit "$temp/pre-commit"
chmod +x "$temp/pre-commit"
cd "$temp"
mkdir src tests
echo 'print("no strict")' > src/bad.luau
bash "$temp/pre-commit" || echo "Expected failure: missing --!strict"
cd -
```

Expected: the script fails loudly on `src/bad.luau` because no `--!strict`.

## Verification

- Both hook variants exist (bash + cmd).
- Installer copies correct variant per OS.
- Hook correctly detects missing strict annotation.

## Commit

```bash
git add hooks/pre-commit hooks/pre-commit.cmd hooks/install-hooks.luau skills/scaffolding-roblox-project/scripts/scaffold.luau skills/adopting-roblox-superpowers/scripts/adopt.luau
git commit -m "feat(hooks): add pre-commit template + cross-platform installer"
```
