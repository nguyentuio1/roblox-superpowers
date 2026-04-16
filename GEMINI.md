# roblox-superpowers — rules for Gemini CLI

## Activation
Gemini CLI loads skills via the `activate_skill` tool. Skill metadata is discovered at session start.

## Mandatory workflow
1. Use the `roblox-feature-workflow` skill for any feature or bugfix in a Roblox project.
2. **Classify every change** as Tier 1 (pure logic), Tier 2 (service-dependent), or Tier 3 (visual / 3D / physics / UI layout). When uncertain, ask the human.
3. **Tier 3 changes REQUIRE human playtest confirmation before commit.** No exceptions.
4. **Never edit scripts in Studio via MCP.** Rojo is the single source of truth for scripts.
5. **Strict Luau (`--!strict`)** required at the top of all new modules.
6. **Conventional Commits** required.
7. **Never bypass git hooks** without explicit human approval.

## MCP permissions
Same as CLAUDE.md.

## Tool-name mapping
Read tool-name mappings from `references/` inside each skill.
