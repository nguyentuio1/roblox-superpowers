# Task 002: Plugin manifests

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001
**Blocks:** 005, 013

## Goal

Create the `package.json` and `plugin.json` manifests so Claude Code recognizes this as a plugin.

## Files

- Create: `package.json`
- Create: `plugin.json`

## Steps

- [ ] **1. Create `package.json`**

```json
{
  "name": "roblox-superpowers",
  "version": "0.1.0",
  "description": "Team-grade Roblox dev workflow plugin for Claude Code and other CLI agents. Extends superpowers with scaffolding, MCP-driven state reading, Luau TDD, security checks, visual-verification gating, and commit/PR/CI integration.",
  "license": "MIT",
  "repository": {
    "type": "git",
    "url": "https://github.com/<user>/roblox-superpowers"
  },
  "keywords": [
    "claude-code",
    "claude-code-plugin",
    "roblox",
    "luau",
    "rojo",
    "wally",
    "lune",
    "jest-lua",
    "selene",
    "stylua",
    "tdd",
    "superpowers"
  ],
  "engines": {
    "node": ">=18"
  }
}
```

- [ ] **2. Create `plugin.json`**

```json
{
  "name": "roblox-superpowers",
  "displayName": "Roblox Superpowers",
  "version": "0.1.0",
  "description": "Team-grade Roblox dev workflow for Claude Code and cross-agent CLIs. Extends superpowers.",
  "author": "<user>",
  "license": "MIT",
  "extends": ["superpowers"],
  "skills": "skills",
  "agents": "agents",
  "commands": "commands",
  "hooks": "hooks/hooks.json"
}
```

- [ ] **3. Create placeholder `hooks/hooks.json`** (content fleshed out in task 012)

```json
{
  "hooks": []
}
```

- [ ] **4. Verify JSON syntax**

```bash
node -e "JSON.parse(require('fs').readFileSync('package.json','utf8')); console.log('package.json OK')"
node -e "JSON.parse(require('fs').readFileSync('plugin.json','utf8')); console.log('plugin.json OK')"
node -e "JSON.parse(require('fs').readFileSync('hooks/hooks.json','utf8')); console.log('hooks.json OK')"
```

Expected: three "OK" lines.

## Verification

All three files parse as valid JSON.

## Commit

```bash
git add package.json plugin.json hooks/hooks.json
git commit -m "chore: add plugin manifests (package.json, plugin.json)"
```
