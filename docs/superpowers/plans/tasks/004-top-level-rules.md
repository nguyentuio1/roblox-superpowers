# Task 004: Top-level rules files

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001
**Blocks:** 013

## Goal

Create the top-level agent-rules documents. These load automatically for each supported agent and establish the mandatory workflow rules.

## Files

- Create: `CLAUDE.md`
- Create: `AGENTS.md`
- Create: `GEMINI.md`

## Steps

- [ ] **1. Create `CLAUDE.md`**

```markdown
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
```

- [ ] **2. Create `AGENTS.md`**

```markdown
# roblox-superpowers — rules for CLI agents (MiniMax, Cursor, Codex, others)

These rules are agent-neutral. If you are Claude Code see `CLAUDE.md`. If you are Gemini CLI see `GEMINI.md`.

## Mandatory workflow
1. Use the `roblox-feature-workflow` skill for any feature or bugfix in a Roblox project. If your runtime exposes slash commands, `/roblox-feature` is the preferred entry point.
2. **Classify every change** as Tier 1 (pure logic), Tier 2 (service-dependent), or Tier 3 (visual / 3D / physics / UI layout). When uncertain, ask the human.
3. **Tier 3 changes REQUIRE human playtest confirmation before commit.** You cannot see the 3D world. Do not claim visual work is "done" on your own.
4. **Never edit scripts in Studio via MCP.** Rojo is the single source of truth for scripts.
5. **Strict Luau (`--!strict`)** required at the top of all new modules.
6. **Conventional Commits** required.
7. **Never bypass git hooks** without explicit human approval.

## Tool-name mapping
If your tool naming differs from Claude Code's (Read, Edit, Write, Bash, Grep, Glob), consult `references/` inside each skill:
- `references/copilot-tools.md`
- `references/codex-tools.md`
- `references/minimax-tools.md`

## MCP permissions
Same as CLAUDE.md.

## If skill loading is unsupported
Skills are written to be executable by following the markdown instructions directly. Open the skill's `AGENTS.md` file and follow its steps in order.
```

- [ ] **3. Create `GEMINI.md`**

```markdown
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
```

- [ ] **4. Verify**

```bash
ls CLAUDE.md AGENTS.md GEMINI.md
```

Expected: all three listed.

## Verification

All three files exist and contain the seven mandatory rules.

## Commit

```bash
git add CLAUDE.md AGENTS.md GEMINI.md
git commit -m "docs: add top-level agent rules (CLAUDE.md, AGENTS.md, GEMINI.md)"
```
