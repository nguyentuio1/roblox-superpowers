# roblox-superpowers Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Each task lives in its own file under `tasks/`. Steps inside each task use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build `roblox-superpowers`, a Claude Code plugin (with cross-agent compat) that brings disciplined, team-grade workflow to Roblox development — extending superpowers with scaffolding, MCP-driven state reading, Luau TDD (tiered), security checks, visual-verification gating, commit/PR/CI integration, and release management.

**Architecture:** Standalone plugin that depends on `superpowers` as a sibling. Skills invoke superpowers sub-skills where available, degrade gracefully otherwise. Three-faced docs (SKILL.md / AGENTS.md / GEMINI.md) for cross-agent compat. Strict Luau everywhere. Rojo = source of truth for scripts; MCP = eyes + test driver. Tiered testing: Lune (fast pure logic) → Studio via MCP (service-dependent) → human playtest (visual).

**Tech Stack:** Rojo, Wally, Rokit, Lune, Selene, StyLua, Jest-Lua, gitleaks, GitHub Actions, robloxstudio-mcp (Inspector edition).

**Spec reference:** `docs/superpowers/specs/2026-04-16-roblox-superpowers-design.md`

---

## How this plan is organized

- **One plan (this file)** + **one file per task** under `tasks/001-…` through `tasks/051-…`.
- Tasks are executed in order. A task is not started until all its `Depends on` tasks are `completed`.
- Each task file is self-contained: goal, files, TDD-style steps with exact code and commands, verification, commit.
- **Use subagent-driven execution**: one subagent per task, reads the task file, executes, reports back.

---

## Phases

| Phase | Tasks | Produces |
|---|---|---|
| **Phase 1 — Foundation & Minimal Viable Workflow** | 001–013 | Installable plugin that reads Studio state, runs basic security, commits. CI on the plugin itself. |
| **Phase 2 — Scaffolding & Adoption** | 014–028 | Plugin can create new Roblox projects (game or library) and retrofit existing ones. Custom Roblox Selene rule pack. |
| **Phase 3 — TDD & Tiered Testing** | 029–037 | Full TDD cycle with tier classification (Lune / Studio-via-MCP / human visual gate). Pre-commit / pre-push hook templates. |
| **Phase 4 — Orchestrator & Release** | 038–051 | `/roblox-feature` end-to-end pipeline, slash commands, release workflow, luau-code-reviewer agent, compliance-artifact PR bodies. |

---

## Task index

### Phase 1 — Foundation
| # | Task | Depends on |
|---|---|---|
| 001 | Initialize plugin repo structure | — |
| 002 | Plugin manifests (`package.json`, `plugin.json`) | 001 |
| 003 | Top-level docs (README, LICENSE, CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT) | 001 |
| 004 | Top-level rules files (CLAUDE.md, AGENTS.md, GEMINI.md) | 001 |
| 005 | Plugin's own GitHub Actions CI | 001, 002 |
| 006 | Skill-testing harness (subagent test runner) | 001 |
| 007 | Skill: `using-roblox-superpowers` | 001, 006 |
| 008 | Skill: `reading-roblox-state` | 001, 006 |
| 009 | Skill: `roblox-security-check` (minimal: Selene + StyLua + gitleaks) | 001, 006 |
| 010 | Skill: `roblox-commit-flow` (basic) | 001, 006 |
| 011 | Cross-agent tool-mapping references | 001 |
| 012 | `hooks/session-start` detector script | 001 |
| 013 | Phase 1 end-to-end smoke test | 002–012 |

### Phase 2 — Scaffolding & Adoption
| # | Task | Depends on |
|---|---|---|
| 014 | Custom Selene Roblox security rule pack | 009 |
| 015 | `templates/game/` toolchain configs (`default.project.json`, `wally.toml`, `selene.toml`, `stylua.toml`, `rokit.toml`) | 014 |
| 016 | `templates/game/.github/` (CI, release, CODEOWNERS, PR/issue templates) | 015 |
| 017 | `templates/game/src/` strict-Luau scaffold | 015 |
| 018 | `templates/game/tests/` scaffold (`jest.config.luau`, example spec) | 015 |
| 019 | `templates/game/` docs + `.vscode/` + root files | 015 |
| 020 | `templates/library/` toolchain configs | 014 |
| 021 | `templates/library/.github/` (CI matrix, `wally publish` on tag) | 020 |
| 022 | `templates/library/src/` + `tests/` scaffold | 020 |
| 023 | `templates/library/` docs + root files | 020 |
| 024 | Skill: `scaffolding-roblox-project` | 015–023 |
| 025 | Skill: `adopting-roblox-superpowers` (idempotent detection + merge) | 015–023 |
| 026 | Template materialization tests | 024 |
| 027 | Adoption idempotency tests | 025 |
| 028 | Phase 2 end-to-end integration test | 024, 025, 026, 027 |

### Phase 3 — TDD & Tiered Testing
| # | Task | Depends on |
|---|---|---|
| 029 | Skill: `luau-tdd` (Jest-Lua in Lune — Tier 1) | 024 |
| 030 | Tier 2 integration (Jest-Lua in Studio via MCP) | 029 |
| 031 | Skill: `verifying-visual-tier` (human gate) | 029 |
| 032 | `hooks/pre-commit` template | 014 |
| 033 | `hooks/pre-push` template | 014 |
| 034 | Tier classification helper | 029 |
| 035 | Integrate TDD with security-check | 029, 014 |
| 036 | Checkpoint artifact writer (JSON logs) | 029 |
| 037 | Phase 3 end-to-end TDD test | 029–036 |

### Phase 4 — Orchestrator & Release
| # | Task | Depends on |
|---|---|---|
| 038 | `commands/roblox-feature.md` | 029, 024 |
| 039 | `commands/roblox-scaffold.md` | 024 |
| 040 | `commands/roblox-adopt.md` | 025 |
| 041 | `commands/roblox-release.md` | 043 |
| 042 | Skill: `roblox-feature-workflow` (orchestrator) | 029, 024, 025, 031, 036 |
| 043 | Skill: `release-roblox-project` | 024 |
| 044 | Agent: `luau-code-reviewer` | 014 |
| 045 | Compliance-artifact aggregator (PR body builder) | 036 |
| 046 | Failure-mode handlers | 042 |
| 047 | Drift detection (MCP ↔ git) | 042 |
| 048 | Integrate with superpowers sub-skills | 042 |
| 049 | Full E2E: `/roblox-feature` on scratch game | 038–048 |
| 050 | README usage examples + video/gif walkthrough placeholder | 049 |
| 051 | v1.0.0 release prep (CHANGELOG, tag) | 049, 050 |

---

## Execution protocol

1. Pick the lowest-numbered task with status `pending` and all `Depends on` tasks `completed`.
2. Open its task file under `tasks/`.
3. Follow steps in order; TDD discipline where applicable (RED → GREEN → REFACTOR, verify RED before GREEN).
4. Mark task `completed` in this plan's status table (append at bottom of file or maintain a `STATUS.md`).
5. Commit at the end of each task using the commit block specified in the task file.

---

## Status tracker

_Updated as tasks complete. Format: `NNN <name>: pending | in_progress | completed`._

```
001 init-plugin-repo: completed
002 plugin-manifests: completed
003 top-level-docs: completed
004 top-level-rules: completed
005 plugin-ci: completed
006 skill-testing-harness: completed
007 skill-using-roblox-superpowers: completed
008 skill-reading-roblox-state: completed
009 skill-roblox-security-check-minimal: completed
010 skill-roblox-commit-flow-basic: completed
011 cross-agent-tool-mapping: completed
012 hooks-session-start: completed
013 phase-1-smoke-test: completed
014 selene-roblox-security-rules: completed
015 game-template-toolchain: completed
016 game-template-github: completed
017 game-template-src: completed
018 game-template-tests: completed
019 game-template-docs: completed
020 library-template-toolchain: completed
021 library-template-github: completed
022 library-template-src-tests: completed
023 library-template-docs: completed
024 skill-scaffolding-roblox-project: completed
025 skill-adopting-roblox-superpowers: completed
026 template-materialization-tests: completed
027 adoption-idempotency-tests: completed
028 phase-2-integration-test: completed
029 skill-luau-tdd: completed
030 tier-2-studio-via-mcp: completed
031 skill-verifying-visual-tier: completed
032 hooks-pre-commit: completed
033 hooks-pre-push: completed
034 tier-classification-helper: completed
035 integrate-tdd-security: completed
036 checkpoint-artifact-writer: completed
037 phase-3-tdd-e2e-test: completed
038 command-roblox-feature: completed
039 command-roblox-scaffold: completed
040 command-roblox-adopt: completed
041 command-roblox-release: completed
042 skill-roblox-feature-workflow: completed
043 skill-release-roblox-project: completed
044 agent-luau-code-reviewer: completed
045 compliance-artifact-aggregator: completed
046 failure-mode-handlers: completed
047 drift-detection: completed
048 integrate-superpowers-subskills: completed
049 full-e2e-roblox-feature: completed
050 readme-usage-examples: completed
051 v1-release-prep: completed
```
