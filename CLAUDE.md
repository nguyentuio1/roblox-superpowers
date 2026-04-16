# roblox-superpowers — rules for Claude Code

## Mandatory workflow
1. Use `/roblox-feature` or the `roblox-feature-workflow` skill for any feature or bugfix in a Roblox project.
2. **Classify every change** as Tier 1 (pure logic), Tier 2 (service-dependent), or Tier 3 (visual / 3D / physics / UI layout). When uncertain, ask the human.
3. **Tier 3 changes REQUIRE human playtest confirmation before commit.** No exceptions. You cannot mark visual work "done" on your own — you cannot see the 3D world.
4. **Never edit scripts in Studio via MCP.** Rojo is the single source of truth for scripts. MCP is read-only plus `execute_luau` REPL only.
5. **Strict Luau (`--!strict`)** required at the top of all new modules.
6. **Conventional Commits** required (`feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`).
7. **Never bypass git hooks** (`--no-verify`) without explicit human approval.

## MCP permissions
- Inspector edition (read-only): safe for all engineers.
- Standard edition: maintainers only; even then, never edits scripts.

## Graceful degradation
If `superpowers` plugin is not installed, skills proceed with reduced rigor and print a one-line install hint.

## Skill priority
Process skills first (brainstorming, debugging, TDD) — they define HOW. Implementation skills second.
