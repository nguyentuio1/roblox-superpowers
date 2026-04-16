# Task 020: Library template — toolchain configs

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 014
**Blocks:** 021, 022, 023, 024, 026

## Goal

Toolchain configs for a Wally-publishable Luau library. Minimal Rojo setup (only for test builds), strict linting/formatting, Wally package declaration.

## Files

- Create: `templates/library/default.project.json`
- Create: `templates/library/wally.toml`
- Create: `templates/library/selene.toml`
- Create: `templates/library/stylua.toml`
- Create: `templates/library/rokit.toml`
- Create: `templates/library/.luaurc`
- Create: `templates/library/.gitignore`
- Create: `templates/library/.gitattributes`

## Steps

- [ ] **1. `templates/library/default.project.json`** — minimal, for test builds

```json
{
    "name": "{{PROJECT_NAME}}",
    "tree": {
        "$className": "DataModel",
        "ReplicatedStorage": {
            "$className": "ReplicatedStorage",
            "{{PROJECT_NAME}}": {
                "$path": "src"
            },
            "Packages": {
                "$path": "Packages"
            }
        }
    }
}
```

- [ ] **2. `templates/library/wally.toml`** — package declaration

```toml
[package]
name = "{{WALLY_SCOPE}}/{{PROJECT_NAME}}"
version = "0.1.0"
description = "{{PROJECT_DESCRIPTION}}"
license = "MIT"
authors = ["{{AUTHOR}}"]
registry = "https://github.com/UpliftGames/wally-index"
realm = "shared"
include = ["default.project.json", "src", "LICENSE", "README.md", "CHANGELOG.md"]

[dependencies]

[dev-dependencies]
Jest = "jsdotlua/jest@3.10.0"
```

- [ ] **3. `templates/library/selene.toml`** — same rule pack as game

```toml
std = "roblox+roblox-security-stdlib"
exclude = ["Packages", "DevPackages", "ServerPackages"]

[config]
unused_variable = "deny"
global_usage = "deny"
deprecated = "deny"
almost_swapped = "deny"
bad_string_escape = "deny"
divide_by_zero = "deny"
empty_if = "warn"
empty_loop = "warn"
high_cyclomatic_complexity = { threshold = 15 }
incorrect_standard_library_use = "deny"
mismatched_arg_count = "deny"
multiple_statements = "deny"
must_use = "deny"
parenthese_conditions = "warn"
shadowing = "deny"
suspicious_reverse_loop = "deny"
type_check_inside_call = "deny"
undefined_variable = "deny"
unscoped_variables = "deny"
```

- [ ] **4. `templates/library/stylua.toml`** — same as game

```toml
column_width = 100
line_endings = "Unix"
indent_type = "Tabs"
indent_width = 4
quote_style = "AutoPreferDouble"
call_parentheses = "Always"
collapse_simple_statement = "Never"
```

- [ ] **5. `templates/library/rokit.toml`**

```toml
[tools]
rojo = "rojo-rbx/rojo@7.4.4"
wally = "UpliftGames/wally@0.3.2"
lune = "lune-org/lune@0.8.9"
selene = "Kampfkarren/selene@0.27.1"
stylua = "JohnnyMorganz/stylua@0.20.0"
```

- [ ] **6. `templates/library/.luaurc`**

```json
{
    "languageMode": "strict",
    "lint": { "*": true },
    "lintErrors": true
}
```

- [ ] **7. `templates/library/.gitignore`**

```
/build
/Packages
/ServerPackages
/DevPackages
*.rbxl
*.rbxlx
*.rbxm
*.rbxmx
*.lock.json
.lune/
.luau-analyze/
.roblox-superpowers/checkpoints/
.DS_Store
Thumbs.db
```

- [ ] **8. `templates/library/.gitattributes`**

```
* text=auto eol=lf
*.rbxl  binary
*.rbxlx binary
*.rbxm  binary
*.rbxmx binary
```

- [ ] **9. Validate**

```bash
node -e "JSON.parse(require('fs').readFileSync('templates/library/default.project.json','utf8'))"
node -e "JSON.parse(require('fs').readFileSync('templates/library/.luaurc','utf8'))"
python -c "import tomllib; [tomllib.load(open(f,'rb')) for f in ['templates/library/wally.toml','templates/library/selene.toml','templates/library/stylua.toml','templates/library/rokit.toml']]; print('TOMLs OK')" 2>/dev/null || echo "install python 3.11+ or node+toml for validation"
```

## Verification

All 8 files exist, all parse.

## Commit

```bash
git add templates/library/default.project.json templates/library/wally.toml templates/library/selene.toml templates/library/stylua.toml templates/library/rokit.toml templates/library/.luaurc templates/library/.gitignore templates/library/.gitattributes
git commit -m "feat(templates): add library template toolchain configs"
```
