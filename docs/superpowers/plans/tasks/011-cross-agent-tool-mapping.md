# Task 011: Cross-agent tool-mapping references

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001
**Blocks:** 013

## Goal

Create reference docs that map Claude Code tool names (Read, Edit, Write, Bash, Grep, Glob) to equivalent tools in Copilot CLI, Codex, and MiniMax, so cross-agent skill instructions resolve correctly.

## Files

- Create: `references/copilot-tools.md`
- Create: `references/codex-tools.md`
- Create: `references/minimax-tools.md`

## Steps

- [ ] **1. Create `references/copilot-tools.md`**

```markdown
# Copilot CLI tool mapping

| Claude Code | Copilot CLI |
|---|---|
| `Read` | `read_file` |
| `Edit` | `write_file` with `overwrite: false` and patch range |
| `Write` | `write_file` |
| `Bash` | `run_shell_cmd` |
| `Grep` | `search_code` |
| `Glob` | `find_files` |
| `Skill` | `skill` (auto-discovered from installed plugins) |

Source: https://github.com/obra/superpowers `skills/using-superpowers/references/copilot-tools.md`.
```

- [ ] **2. Create `references/codex-tools.md`**

```markdown
# OpenAI Codex CLI tool mapping

| Claude Code | Codex CLI |
|---|---|
| `Read` | `view` |
| `Edit` | `patch` / `apply_patch` |
| `Write` | `create_file` |
| `Bash` | `shell` |
| `Grep` | use `shell` with `rg` |
| `Glob` | use `shell` with `fd` or `find` |
| `Skill` | no direct equivalent — load skill content with `view` and follow instructions manually |

Source: superpowers upstream.
```

- [ ] **3. Create `references/minimax-tools.md`**

```markdown
# MiniMax CLI tool mapping (provisional)

MiniMax's CLI skill-loading conventions are not yet fully standardized across distributions. This file documents the best-effort mapping as of the plugin's v0.1 release and will be updated as MiniMax ships official docs.

| Claude Code | MiniMax equivalent |
|---|---|
| `Read` | filesystem read primitive (`fs.read`, `read_file`, or `cat` via shell) |
| `Edit` | filesystem write primitive with patch semantics |
| `Write` | filesystem write primitive |
| `Bash` | shell execution primitive |
| `Grep` | shell + `rg` or equivalent |
| `Glob` | shell + `find` / `fd` |
| `Skill` | no built-in skill system — treat `skills/<name>/AGENTS.md` as raw instructions to follow |

## Fallback pattern

If MiniMax (or any CLI) does not expose a skill-loading system, the agent follows these steps:

1. Open `AGENTS.md` at the repo root to learn plugin rules.
2. When another skill is referenced (e.g., "invoke `luau-tdd`"), open `skills/luau-tdd/AGENTS.md` and follow its instructions as if reading a recipe.
3. Use whatever filesystem and shell primitives the runtime provides to execute commands.

## Open questions (resolve in task 048 or when MiniMax publishes an official CLI spec)

- Does MiniMax load plugin manifests automatically?
- Is there a `plugins/` or `skills/` discovery path?
- Does it respect `AGENTS.md` as a convention?

Update this file as answers land.
```

- [ ] **4. Verify**

```bash
ls references/
```

Expected: `copilot-tools.md codex-tools.md minimax-tools.md`.

## Verification

All three mapping files exist with the tables as shown.

## Commit

```bash
git add references/
git commit -m "docs: add cross-agent tool-name mapping references (copilot, codex, minimax)"
```
