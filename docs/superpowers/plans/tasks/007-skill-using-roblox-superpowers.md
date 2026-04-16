# Task 007: Skill `using-roblox-superpowers`

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001, 006
**Blocks:** 013

## Goal

The entry/discovery skill. Equivalent to `superpowers:using-superpowers`. When a user's task touches a Roblox project, this skill fires first and routes to the right downstream skill.

## Files

- Create: `skills/using-roblox-superpowers/SKILL.md`
- Create: `skills/using-roblox-superpowers/AGENTS.md`
- Create: `skills/using-roblox-superpowers/GEMINI.md`

## Steps

- [ ] **1. Verify the failing test is still red**

```bash
lune run tests/run-all.luau
```

Expected: `skill directory missing: skills/using-roblox-superpowers`.

- [ ] **2. Create `skills/using-roblox-superpowers/SKILL.md`**

```markdown
---
name: using-roblox-superpowers
description: Use at the start of any Roblox-related task — routes to the correct roblox-superpowers skill based on what the user is asking for. Required before any Roblox code or MCP action.
---

# Using roblox-superpowers

## When to invoke

The instant a user's request touches a Roblox project (mentions Roblox, Luau, Rojo, Wally, `.project.json`, `.luau`, DataStore, RemoteEvents, experience, place file, etc.), invoke this skill **before** any other action.

## Routing table

| User intent | Invoke |
|---|---|
| "create a new Roblox game/library/project" | `scaffolding-roblox-project` |
| "add roblox-superpowers to existing project" | `adopting-roblox-superpowers` |
| "add / implement / build / fix <feature>" in a Roblox project | `roblox-feature-workflow` |
| "inspect / show me / what's in" Roblox state | `reading-roblox-state` |
| "run tests", "write test first", TDD request | `luau-tdd` |
| "check security", "lint", "audit" | `roblox-security-check` |
| "commit", "push", "open PR" | `roblox-commit-flow` |
| "release", "publish", "tag version" | `release-roblox-project` |
| anything involving 3D / visual / physics / UI layout | invoke target skill AND `verifying-visual-tier` |

## Mandatory rules (repeat to yourself before acting)

1. Classify Tier 1 (pure) / Tier 2 (service-dependent) / Tier 3 (visual). When uncertain, ASK.
2. Tier 3 requires human playtest confirmation. You cannot see 3D — you cannot certify visual work.
3. Rojo is the single source of truth for scripts. MCP is read + REPL only.
4. Strict Luau (`--!strict`) at the top of every new module.
5. Conventional Commits always.

## MCP connection check

Before invoking any skill that reads Studio state (`reading-roblox-state`, `luau-tdd` Tier 2), ping the MCP server. If unreachable, stop and tell the human to enable the plugin in Studio Settings and load the `robloxstudio-mcp` plugin.

## If superpowers is missing

Many skills invoke superpowers sub-skills (`test-driven-development`, `finishing-a-development-branch`, etc.). If superpowers is not installed, proceed with reduced rigor and print: `Install 'superpowers' for full TDD/review discipline.`

## Do not

- Do not edit scripts via MCP. Ever.
- Do not mark visual work "done" without human playtest confirmation.
- Do not skip the tier classification step.
- Do not `--no-verify` git hooks.
```

- [ ] **3. Create `skills/using-roblox-superpowers/AGENTS.md`**

Same content as SKILL.md with frontmatter adjusted:

```markdown
---
name: using-roblox-superpowers
description: Agent-neutral entry point for Roblox work. Read this before any Roblox task.
---

# Using roblox-superpowers (agent-neutral)

[Same body as SKILL.md — omitted here for brevity. Copy from SKILL.md verbatim, change "Claude" references (there are none in this skill) and add below.]

## Tool-name mapping
If your runtime uses different tool names than Claude Code (Read/Edit/Write/Bash/Grep/Glob), consult `references/` inside the relevant skill.
```

*(Implementer: copy the SKILL.md body below the frontmatter, add the "Tool-name mapping" section above at the end.)*

- [ ] **4. Create `skills/using-roblox-superpowers/GEMINI.md`**

```markdown
---
name: using-roblox-superpowers
description: Gemini CLI entry point for Roblox work. Activated via activate_skill.
---

# Using roblox-superpowers (Gemini CLI)

[Same body as SKILL.md. Replace "invoke <skill>" with "call activate_skill with <skill>".]
```

*(Implementer: take the SKILL.md routing table and body, replace invocation verbs with Gemini's `activate_skill` convention.)*

- [ ] **5. Re-run the harness — expect the sample scenario to PASS now**

```bash
lune run tests/run-all.luau
```

Expected:
```
  PASS  using-roblox-superpowers / agent receives a Roblox task and invokes the correct entry skill

Results: 1 passed, 0 failed.
```

Exit code: 0.

## Verification

- Skill dir + three docs exist.
- Harness reports PASS.
- Routing table covers all 10 skills listed in the plan.

## Commit

```bash
git add skills/using-roblox-superpowers/
git commit -m "feat(skill): add using-roblox-superpowers entry/discovery skill"
```
