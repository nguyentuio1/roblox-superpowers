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
