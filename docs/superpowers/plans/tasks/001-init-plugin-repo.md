# Task 001: Initialize plugin repo structure

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** —
**Blocks:** all downstream tasks

## Goal

Create the top-level directory tree for `roblox-superpowers` plus `.gitignore` and `.gitattributes`, so every later task has a known-good place to drop files.

## Files

- Create: `skills/`, `agents/`, `commands/`, `hooks/`, `templates/game/`, `templates/library/`, `references/`, `scripts/`, `tests/`
- Create: `.gitignore`
- Create: `.gitattributes`

## Steps

- [ ] **1. Create directory tree**

```bash
cd "C:/Users/tbare/Downloads/Roblox-superpowers"
mkdir -p skills agents commands hooks/session-start templates/game templates/library references scripts tests
```

- [ ] **2. Create `.gitignore`**

```
# Roblox / Luau
*.rbxl
*.rbxlx
*.rbxm
*.rbxmx
build/
Packages/
ServerPackages/
DevPackages/

# Toolchain
.lune/
.luau-analyze/
*.luaurc.bak

# Node / editor
node_modules/
.vscode/*.log
.idea/
.DS_Store

# Plugin-local
.roblox-superpowers/checkpoints/
*.local.json

# OS
Thumbs.db
```

- [ ] **3. Create `.gitattributes`**

```
* text=auto eol=lf
*.rbxl  binary
*.rbxlx binary
*.rbxm  binary
*.rbxmx binary
*.png   binary
*.jpg   binary
*.ogg   binary
*.mp3   binary
*.wav   binary
*.fbx   binary
```

- [ ] **4. Verify structure**

```bash
ls -d skills agents commands hooks templates/game templates/library references scripts tests
ls -a .gitignore .gitattributes
```

Expected: all nine directories exist and both dotfiles present.

## Verification

`git status` shows nine untracked directories (empty → won't show until files added) plus `.gitignore` and `.gitattributes`.

## Commit

```bash
git add .gitignore .gitattributes
git commit -m "chore: initialize plugin repo structure"
```
