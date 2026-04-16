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
