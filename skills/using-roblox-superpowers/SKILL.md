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
