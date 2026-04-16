# Task 024: Skill `scaffolding-roblox-project`

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 015, 016, 017, 018, 019, 020, 021, 022, 023
**Blocks:** 026, 028, 029, 038, 039, 042, 043

## Goal

Skill that materializes a fresh Roblox project from the `templates/game/` or `templates/library/` tree, substituting placeholders (`{{PROJECT_NAME}}`, `{{WALLY_SCOPE}}`, `{{AUTHOR}}`, `{{GITHUB_ORG}}`, `{{CONTACT_DOMAIN}}`, `{{PROJECT_DESCRIPTION}}`) with user-provided values.

## Files

- Create: `skills/scaffolding-roblox-project/SKILL.md`
- Create: `skills/scaffolding-roblox-project/AGENTS.md`
- Create: `skills/scaffolding-roblox-project/GEMINI.md`
- Create: `skills/scaffolding-roblox-project/scripts/scaffold.luau`
- Create: `tests/fixtures/scaffold-basic.json`

## Steps

- [ ] **1. Scenario fixture**

`tests/fixtures/scaffold-basic.json`:

```json
{
  "skill": "scaffolding-roblox-project",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "scaffolding-roblox-project" }
}
```

- [ ] **2. Verify RED**

```bash
lune run tests/run-all.luau
```

Expected: FAIL for `scaffolding-roblox-project`.

- [ ] **3. Create `skills/scaffolding-roblox-project/scripts/scaffold.luau`**

```lua
--!strict
--[[
    Materialize a Roblox project template into a target directory.
    Usage:
      lune run scaffold.luau <game|library> <target-dir> <vars-json>

    vars-json is a JSON string of placeholder substitutions:
      {"PROJECT_NAME":"MyGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane",
       "GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com",
       "PROJECT_DESCRIPTION":"A thing"}
]]

local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local args = process.args
if #args < 3 then
    print("usage: lune run scaffold.luau <game|library> <target-dir> <vars-json>")
    process.exit(2)
end

local kind = args[1]
local target = args[2]
local vars = serde.decode("json", args[3]) :: { [string]: string }

if kind ~= "game" and kind ~= "library" then
    print(`unknown kind: {kind}`)
    process.exit(2)
end

local pluginRoot = process.env.ROBLOX_SUPERPOWERS_ROOT or process.cwd
local src = pluginRoot .. "/templates/" .. kind
if not fs.isDir(src) then
    print(`template not found: {src}`)
    process.exit(1)
end

if fs.isDir(target) and #fs.readDir(target) > 0 then
    print(`target exists and is non-empty: {target} — refusing to overwrite. Use adopting-roblox-superpowers instead.`)
    process.exit(1)
end
fs.writeDir(target)

local function substitute(s: string): string
    for k, v in vars do
        s = s:gsub("{{" .. k .. "}}", (v:gsub("%%", "%%%%")))
    end
    return s
end

local function isBinary(path: string): boolean
    return path:match("%.rbxl$") or path:match("%.rbxlx$")
        or path:match("%.png$") or path:match("%.jpg$")
        or path:match("%.ogg$") or path:match("%.mp3$")
        or path:match("%.wav$") or path:match("%.fbx$") ~= nil
end

local function copyTree(from: string, to: string)
    for _, e in fs.readDir(from) do
        local f = from .. "/" .. e
        local t = to .. "/" .. e
        if fs.isDir(f) then
            fs.writeDir(t)
            copyTree(f, t)
        else
            if isBinary(f) then
                fs.copy(f, t)
            else
                local content = fs.readFile(f)
                fs.writeFile(t, substitute(content))
            end
        end
    end
end

copyTree(src, target)

-- Handle LICENSE.template → LICENSE
local licenseTemplate = target .. "/LICENSE.template"
if fs.isFile(licenseTemplate) then
    local choice = vars.LICENSE or "MIT"
    local licenseText
    if choice == "MIT" then
        licenseText = string.format([[
MIT License

Copyright (c) %s %s

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]], os.date("%Y"), vars.AUTHOR or "the authors")
    else
        licenseText = `Replace this file with the text of the ${choice} license.`
    end
    fs.writeFile(target .. "/LICENSE", licenseText)
    fs.removeFile(licenseTemplate)
end

-- Stamp rule-pack version
fs.writeDir(target .. "/.roblox-superpowers")
fs.writeFile(target .. "/.roblox-superpowers/rule-pack-version", "1.0.0\n")

print(`Scaffolded {kind} → {target}`)
```

- [ ] **4. Create `skills/scaffolding-roblox-project/SKILL.md`**

```markdown
---
name: scaffolding-roblox-project
description: Bootstrap a new Roblox game or library from the roblox-superpowers templates with strict-Luau, CI, CODEOWNERS, and security baseline from day one.
---

# scaffolding-roblox-project

## When to invoke

- User says "start a new Roblox project / game / library", "create a new game", etc.
- `/roblox-scaffold` slash command.
- First step of `/roblox-feature` when no `default.project.json` exists in the cwd.

## Prerequisites

User must have Rokit installed (one-time setup per engineer). If missing, tell them:

> Install Rokit: https://github.com/rojo-rbx/rokit/releases
> Then `rokit self-install` once.

## Steps

### 1. Ask the user

- **Game or library?** (`game` / `library`)
- **Project name** — PascalCase, no spaces (e.g., `MyAwesomeGame`, `PromiseUtils`).
- **Target directory** — absolute path. Must be empty or non-existent.
- **Wally scope** — your Wally org (e.g., your GitHub username lowercase). Optional for games; required for publishable libraries.
- **Author name** — for LICENSE.
- **GitHub org** — for CODEOWNERS (fallback: same as Wally scope).
- **Contact domain** — for `security@<domain>` in SECURITY.md.
- **Project description** — one-line summary (library only).
- **License** — `MIT` (default), `Apache-2.0`, `GPL-3.0`, or `custom` (user handles the LICENSE file themselves).

### 2. Materialize

```bash
vars='{"PROJECT_NAME":"<name>","WALLY_SCOPE":"<scope>","AUTHOR":"<author>","GITHUB_ORG":"<org>","CONTACT_DOMAIN":"<domain>","PROJECT_DESCRIPTION":"<desc>","LICENSE":"MIT"}'
lune run skills/scaffolding-roblox-project/scripts/scaffold.luau game /path/to/target "$vars"
```

### 3. Initialize git

```bash
cd /path/to/target
git init -b main
git add .
git commit -m "chore: initial scaffold via roblox-superpowers"
```

### 4. Install tools + deps

```bash
rokit install
wally install
```

### 5. Run the initial test suite

```bash
lune run tests/run-all.luau
```

Expected: all example tests PASS. If anything fails, the scaffold is broken — file an issue against roblox-superpowers.

### 6. Remind the user about branch protection

Link them to `docs/branch-protection.md` and tell them to configure it on GitHub after pushing.

## Do not

- Do not overwrite existing non-empty directories. Use `adopting-roblox-superpowers` instead.
- Do not commit LICENSE.template — it must be converted or removed before commit.
- Do not skip running the initial test suite.
```

- [ ] **5. Create `AGENTS.md` and `GEMINI.md`** — mirror SKILL.md body, adjust frontmatter only.

- [ ] **6. Verify structure harness pass**

```bash
lune run tests/run-all.luau
```

Expected: `scaffolding-roblox-project / skill structure exists — PASS`.

## Verification

- Skill + script exist.
- Harness passes.
- Task 026 (materialization tests) will verify actual scaffolding works.

## Commit

```bash
git add skills/scaffolding-roblox-project/ tests/fixtures/scaffold-basic.json
git commit -m "feat(skill): add scaffolding-roblox-project (game + library template materializer)"
```
