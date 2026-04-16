# Task 015: Game template — toolchain configs

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 014
**Blocks:** 016, 017, 018, 019, 024, 026

## Goal

Create the toolchain config files that every scaffolded Roblox game gets: Rojo project file, Wally manifest, Selene config (using the rule pack from task 014), StyLua config, Rokit toolchain.

## Files

- Create: `templates/game/default.project.json`
- Create: `templates/game/wally.toml`
- Create: `templates/game/selene.toml`
- Create: `templates/game/stylua.toml`
- Create: `templates/game/rokit.toml`
- Create: `templates/game/.luaurc`
- Create: `templates/game/.gitignore`
- Create: `templates/game/.gitattributes`

## Steps

- [ ] **1. `templates/game/default.project.json`** — Rojo project layout

```json
{
    "name": "{{PROJECT_NAME}}",
    "globIgnorePaths": ["**/*.spec.luau"],
    "tree": {
        "$className": "DataModel",
        "ReplicatedStorage": {
            "$className": "ReplicatedStorage",
            "Shared": {
                "$path": "src/shared"
            },
            "Packages": {
                "$path": "Packages"
            }
        },
        "ServerScriptService": {
            "$className": "ServerScriptService",
            "Server": {
                "$path": "src/server"
            }
        },
        "StarterPlayer": {
            "$className": "StarterPlayer",
            "StarterPlayerScripts": {
                "$className": "StarterPlayerScripts",
                "Client": {
                    "$path": "src/client"
                }
            }
        },
        "Workspace": {
            "$className": "Workspace",
            "$properties": {
                "FilteringEnabled": true
            }
        },
        "SoundService": {
            "$className": "SoundService",
            "$properties": {
                "RespectFilteringEnabled": true
            }
        }
    }
}
```

Note `{{PROJECT_NAME}}` is a template placeholder — the scaffolding skill (task 024) substitutes the real project name.

- [ ] **2. `templates/game/wally.toml`**

```toml
[package]
name = "{{WALLY_SCOPE}}/{{PROJECT_NAME}}"
version = "0.1.0"
registry = "https://github.com/UpliftGames/wally-index"
realm = "shared"

[dependencies]
Jest = "jsdotlua/jest@3.10.0"
Promise = "evaera/promise@4.0.0"

[dev-dependencies]
TestService = "roblox/test-ez@0.0.0"  # optional peer
```

Test-time Jest-Lua is in `[dependencies]` because tests run in both Lune and Studio.

- [ ] **3. `templates/game/selene.toml`** — using the rule pack from task 014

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

- [ ] **4. `templates/game/stylua.toml`**

```toml
column_width = 100
line_endings = "Unix"
indent_type = "Tabs"
indent_width = 4
quote_style = "AutoPreferDouble"
call_parentheses = "Always"
collapse_simple_statement = "Never"
```

- [ ] **5. `templates/game/rokit.toml`**

```toml
[tools]
rojo = "rojo-rbx/rojo@7.4.4"
wally = "UpliftGames/wally@0.3.2"
lune = "lune-org/lune@0.8.9"
selene = "Kampfkarren/selene@0.27.1"
stylua = "JohnnyMorganz/stylua@0.20.0"
```

- [ ] **6. `templates/game/.luaurc`** — Luau LSP config with strict defaults

```json
{
    "languageMode": "strict",
    "lint": {
        "*": true
    },
    "lintErrors": true
}
```

- [ ] **7. `templates/game/.gitignore`**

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
.vscode/*.log
```

- [ ] **8. `templates/game/.gitattributes`**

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

- [ ] **9. Validate syntax of each**

```bash
node -e "JSON.parse(require('fs').readFileSync('templates/game/default.project.json','utf8'))"
node -e "JSON.parse(require('fs').readFileSync('templates/game/.luaurc','utf8'))"
python -c "import tomllib; [tomllib.load(open(f,'rb')) for f in ['templates/game/wally.toml','templates/game/selene.toml','templates/game/stylua.toml','templates/game/rokit.toml']]; print('TOMLs OK')" 2>/dev/null \
  || node -e "const toml=require('toml'); ['templates/game/wally.toml','templates/game/selene.toml','templates/game/stylua.toml','templates/game/rokit.toml'].forEach(f => toml.parse(require('fs').readFileSync(f,'utf8'))); console.log('TOMLs OK')"
```

## Verification

All 8 files exist and parse.

## Commit

```bash
git add templates/game/default.project.json templates/game/wally.toml templates/game/selene.toml templates/game/stylua.toml templates/game/rokit.toml templates/game/.luaurc templates/game/.gitignore templates/game/.gitattributes
git commit -m "feat(templates): add game template toolchain configs"
```
