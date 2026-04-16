# roblox-superpowers — rules for CLI agents (MiniMax, Cursor, Codex, others)

These rules are agent-neutral. If you are Claude Code see `CLAUDE.md`. If you are Gemini CLI see `GEMINI.md`.

## Mandatory workflow
1. Use the `roblox-feature-workflow` skill for any feature or bugfix in a Roblox project. If your runtime exposes slash commands, `/roblox-feature` is the preferred entry point.
2. **Classify every change** as Tier 1 (pure logic), Tier 2 (service-dependent), or Tier 3 (visual / 3D / physics / UI layout). When uncertain, ask the human.
3. **Tier 3 changes REQUIRE human playtest confirmation before commit.** You cannot see the 3D world. Do not claim visual work is "done" on your own.
4. **Never edit scripts in Studio via MCP.** Rojo is the single source of truth for scripts.
5. **Strict Luau (`--!strict`)** required at the top of all new modules.
6. **Conventional Commits** required. Allowed types: `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`, `perf:`, `ci:`, `build:`, `style:`, `revert:`.
7. **Never bypass git hooks** (including `--no-verify`, `HUSKY=0`, or disabling `core.hooksPath`) without explicit human approval.

## Tool-name mapping
If your tool naming differs from Claude Code's (Read, Edit, Write, Bash, Grep, Glob), consult `references/` inside each skill:
- `references/copilot-tools.md`
- `references/codex-tools.md`
- `references/minimax-tools.md`

## MCP permissions
- **Inspector edition (read-only)**: safe default for all engineers. 21 tools including playtest control.
- **Standard edition**: maintainers only. Even then, never edits scripts — Rojo is the single source of truth for scripts.
- **CI**: no MCP connection. CI runs Lune only.

## If skill loading is unsupported
Skills are written to be executable by following the markdown instructions directly. Open the skill's `AGENTS.md` file and follow its steps in order.
