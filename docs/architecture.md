# Architecture

## Extension model

`roblox-superpowers` is a standalone Claude Code plugin that depends on `superpowers` as a sibling — **not a fork**. Roblox-specific skills invoke superpowers skills as sub-skills (e.g., `luau-tdd` → `superpowers:test-driven-development`). If superpowers is missing, skills degrade gracefully with a hint.

## Cross-agent compatibility

Every skill ships three doc faces:
- `SKILL.md` — Claude Code
- `AGENTS.md` — MiniMax and generic CLIs
- `GEMINI.md` — Gemini CLI

Tool-name mappings per agent live in `references/`.

## Pipeline

```
      ┌────────────────────────┐
      │ /roblox-feature "..."  │
      └────────────┬───────────┘
                   ▼
         roblox-feature-workflow (orchestrator)
                   │
    ┌──────────────┴──────────────────────┐
    ▼                                      ▼
  Scaffold / Adopt               Read Studio state (MCP)
  (if needed)                            │
                                         ▼
                                Classify tier (1/2/3)
                                         │
            ┌────────────────────────────┴──────────────────┐
            ▼ Tier 1 or 2                                    ▼ Tier 3
          luau-tdd (Lune or Studio-via-MCP)         verifying-visual-tier
                                                    (human plays, confirms)
            └────────────────────────────┬──────────────────┘
                                         ▼
                                roblox-security-check
                                 (Selene + AST rules
                                  + StyLua + gitleaks)
                                         │
                                         ▼
                                roblox-commit-flow
                                  commit + push + PR
                                  (body = checkpoint artifacts)
                                         │
                                         ▼
                           Dispatch luau-code-reviewer
                                         │
                                         ▼
                                    Watch CI
```

## Compliance artifacts

Every stage writes a JSON file to `.roblox-superpowers/checkpoints/<run-id>/`:

- `context.json` — what was read from Studio
- `tier-classification.json` — recommended tier + hits
- `tests.json` — Lune + Studio-via-MCP pass/total
- `security.json` — tool-by-tool pass/fail + violations
- `visual-tier.json` — human confirmations + override flag
- `drift.json` — Studio/git divergence check

The commit-flow aggregator reads all six and builds the PR body.

## Source-of-truth rules

- **Scripts**: Rojo only. Never edit via MCP, even with Standard edition.
- **Wally deps**: git tracks `wally.toml`; `Packages/` is gitignored.
- **Place files** (`.rbxl`): CI builds from `default.project.json`; binary commits avoided.
- **Config files** (`rokit.toml`, `selene.toml`, etc.): git is authoritative.

## Tier model

| Tier | Surface area | Tooling |
|---|---|---|
| 1 | Pure Luau — math, data, state machines, serialization | Jest-Lua + Lune (sub-second loop) |
| 2 | Roblox services — DataStore, Players, RemoteEvents | Jest-Lua + Studio via MCP (seconds) |
| 3 | Visual — animations, VFX, physics, UI layout | Human playtest with timestamped confirmation |

AI **cannot** certify Tier 3 work. This is documented, not a loophole.
