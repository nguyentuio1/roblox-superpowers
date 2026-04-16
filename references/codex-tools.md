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
