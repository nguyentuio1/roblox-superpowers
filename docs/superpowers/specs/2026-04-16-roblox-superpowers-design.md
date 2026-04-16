# roblox-superpowers — Design Spec

**Date:** 2026-04-16
**Status:** Design approved by user; ready for implementation planning
**Author(s):** user + Claude (brainstorming session)

## 1. Summary

`roblox-superpowers` is a Claude Code plugin (and cross-agent skill pack) that brings a disciplined, team-grade engineering workflow to Roblox development. It extends the `superpowers` plugin without forking it, adding Roblox-specific skills for project scaffolding, reading live Studio state via MCP, test-driven Luau development, security + lint checks, visual-verification gating, commit/PR/CI integration, and release management.

Target persona: **a professional Roblox studio dev team**. The plugin is designed for multi-engineer repos under branch protection, code review, and CI gating — while remaining usable by solo developers.

## 2. Goals

- Replace ad-hoc Roblox AI workflows with a single, disciplined pipeline: **read → TDD → security/lint → visual gate → commit → PR → CI**.
- Keep Rojo as the single source of truth for scripts; use MCP for **reading state and driving playtests**, not for persistent writes.
- Enforce tiered testing: pure logic (Tier 1, fast, Lune), service-dependent (Tier 2, Studio-via-MCP), visual/3D (Tier 3, **human-verified only** — the plugin refuses to mark visual work "done" without human confirmation).
- Ship a professional-grade baseline: strict Luau, Conventional Commits, CODEOWNERS, branch protection guidance, GitHub Actions CI, SECURITY.md, CHANGELOG.
- Work for Claude Code primarily, with MiniMax and other CLI agents via `AGENTS.md` fallback.
- Be publishable — the plugin is itself a small, well-documented, testable repo.

## 3. Non-goals

- Not a game engine, framework, or runtime library. It's a development *workflow* plugin.
- Not a replacement for Rojo, Wally, Lune, Selene, or StyLua — it orchestrates them.
- Not a 3D/visual test automation system. AI cannot see the 3D world; the plugin makes this explicit rather than pretending otherwise.
- Does not install the Roblox CLI toolchain itself; users provision via Rokit. Plugin checks for presence and reports missing tools.
- Does not support MCP persistent script writes. Scripts flow only via Rojo.
- No DataStore migration management, performance profiling, or auto-docstring generation in v1 (deferred).

## 4. Target persona & use-cases

**Primary persona**: an engineer on a professional Roblox studio dev team (3-50 engineers), working in a Rojo-synced repo with CI, branch protection, and peer review.

**Secondary persona**: a solo developer or small indie team who wants professional workflow discipline without the overhead of figuring it out from scratch.

**Top use-cases**:
1. Start a new Roblox game or library with everything wired correctly from day one (`/roblox-scaffold`).
2. Retrofit the workflow onto an existing Roblox repo without clobbering its setup (`/roblox-adopt`).
3. Implement a feature or bugfix end-to-end with TDD, security, and compliance artifacts in the PR (`/roblox-feature "..."`).
4. Publish a Wally library release (`/roblox-release`).

## 5. Architecture

### 5.1 Extension model

`roblox-superpowers` is a **standalone Claude Code plugin** that depends on `superpowers` as a sibling. It does NOT fork or modify `superpowers`. Instead, its skills *invoke* superpowers skills as sub-skills.

Concretely:
- `luau-tdd` invokes `superpowers:test-driven-development` for the TDD discipline layer, adding Luau/Jest-Lua specifics on top.
- `roblox-commit-flow` invokes `superpowers:finishing-a-development-branch` and `superpowers:requesting-code-review`.
- `roblox-feature-workflow` invokes `superpowers:brainstorming` as the first step when the user's description is ambiguous.

If `superpowers` is not installed, each skill degrades gracefully with a one-line hint ("install superpowers for full experience") and proceeds with reduced rigor rather than failing.

### 5.2 Multi-agent compatibility layer

Every skill ships three documentation faces for the same content:
- `SKILL.md` — Claude Code primary, uses Claude Code tool names and skill invocation conventions.
- `AGENTS.md` — agent-neutral. MiniMax and other general CLIs read this.
- `GEMINI.md` — Gemini CLI, references `activate_skill` and Gemini metadata conventions.

Tool-name mapping references live in each skill's `references/` folder: `copilot-tools.md`, `codex-tools.md`, `minimax-tools.md`.

Skills are written so they can be executed from raw markdown instructions, not tied to a specific skill-loading mechanism. Any agent that can read `AGENTS.md` and follow step-by-step instructions will work.

### 5.3 Repo layout

```
roblox-superpowers/
├── package.json, plugin.json            # Plugin manifest + metadata
├── README.md, CHANGELOG.md, LICENSE
├── CLAUDE.md, AGENTS.md, GEMINI.md      # Top-level agent rules
├── SECURITY.md                          # MCP permission model, reporting
├── CONTRIBUTING.md
├── skills/
│   ├── using-roblox-superpowers/        # Discovery/entry skill
│   ├── scaffolding-roblox-project/
│   ├── adopting-roblox-superpowers/
│   ├── reading-roblox-state/
│   ├── luau-tdd/
│   ├── roblox-security-check/
│   ├── verifying-visual-tier/
│   ├── roblox-commit-flow/
│   ├── release-roblox-project/
│   └── roblox-feature-workflow/         # Orchestrator
├── agents/
│   └── luau-code-reviewer.md
├── commands/
│   ├── roblox-feature.md
│   ├── roblox-scaffold.md
│   ├── roblox-adopt.md
│   └── roblox-release.md
├── hooks/
│   ├── hooks.json
│   ├── session-start/                   # Session-start hook script
│   ├── pre-commit                       # Git pre-commit hook (templates to projects)
│   └── pre-push                         # Git pre-push hook (templates to projects)
├── templates/
│   ├── game/
│   └── library/
├── references/                          # Cross-agent tool mappings
│   ├── copilot-tools.md
│   ├── codex-tools.md
│   └── minimax-tools.md
├── scripts/                             # Internal plugin scripts
└── tests/                               # Plugin self-tests (skill-testing subagents)
```

## 6. Tech stack (for the Roblox projects this plugin creates)

| Concern | Tool |
|---|---|
| Studio ↔ IDE sync | **Rojo** |
| Package manager | **Wally** |
| Toolchain manager | **Rokit** (or aftman) |
| Luau runtime outside Studio | **Lune** |
| Linter | **Selene** (with custom Roblox security rule pack) |
| Formatter | **StyLua** |
| Test framework | **Jest-Lua** (runs in both Lune and Studio) |
| Secret scanner | **gitleaks** |
| MCP server | **robloxstudio-mcp (Inspector edition)** — 21 read-only tools |
| CI | **GitHub Actions** |
| Commit convention | **Conventional Commits** |
| Versioning | **Semantic Versioning** |

## 7. Components

### 7.1 Skills catalog

| # | Skill | Purpose | Sub-skills used |
|---|---|---|---|
| 1 | `using-roblox-superpowers` | Entry/discovery. Teaches agents the skill-priority-before-action rule for Roblox work. | — |
| 2 | `scaffolding-roblox-project` | Bootstrap new game or library. Generates full project tree with strict-Luau defaults, CI, CODEOWNERS, branch-protection guide. | — |
| 3 | `adopting-roblox-superpowers` | Non-destructive retrofit of existing Roblox projects. Idempotent; shows a diff before applying. | — |
| 4 | `reading-roblox-state` | Drives robloxstudio-mcp read tools (`get_file_tree`, `get_script_source`, `grep_scripts`, `get_instance_properties`, `get_selection`, `get_playtest_output`) and `execute_luau` as REPL. | — |
| 5 | `luau-tdd` | TDD with Jest-Lua in Lune (Tier 1) or Studio-via-MCP (Tier 2). Rigid red-green-refactor discipline. Coverage threshold configurable (default 80% on pure-logic modules). | `superpowers:test-driven-development` |
| 6 | `roblox-security-check` | Selene + Roblox security rule pack, StyLua `--check`, strict-Luau check, gitleaks. Emits structured report consumed by commit-flow. | — |
| 7 | `verifying-visual-tier` | The "AI stops, human plays" gate. Halts workflow, gives human a specific playtest checklist, requires timestamped confirmation to proceed. | — |
| 8 | `roblox-commit-flow` | Conventional commit, push, PR creation, CODEOWNERS auto-request, dispatches `luau-code-reviewer`, watches CI. | `superpowers:finishing-a-development-branch`, `superpowers:requesting-code-review` |
| 9 | `release-roblox-project` | Tag version, update CHANGELOG, `wally publish` for libraries, GitHub release creation. Gated on green CI + maintainer approval. | — |
| 10 | `roblox-feature-workflow` | Orchestrator. Drives the full pipeline end-to-end with checkpoints. | all of the above |

### 7.2 Agent: `luau-code-reviewer`

Adapted from `superpowers:code-reviewer` with Roblox-specific checks:
- Client/server trust boundary violations
- Unvalidated RemoteEvent/RemoteFunction arguments
- `loadstring`, `require(assetId)` with dynamic IDs
- DataStore key construction using unsanitized user input
- Missing `--!strict` annotations on public module APIs
- Jest-Lua test quality (tests behavior, not implementation; one behavior per test)
- **Wally dependency changes flagged** — new deps require senior reviewer sign-off
- CODEOWNERS compliance check
- Test tier classification sanity-check (catches miscategorized visual work)

### 7.3 Slash commands

| Command | Purpose |
|---|---|
| `/roblox-feature "<description>"` | Full pipeline. Scaffolds if new, adopts if legacy, then TDD → security → visual gate → commit/PR. Primary entry point. |
| `/roblox-scaffold` | Only scaffold a new game or library. |
| `/roblox-adopt` | Only retrofit an existing project. |
| `/roblox-release` | Only run release workflow (tag + changelog + publish + GitHub release). |

Individual skills remain invocable directly (e.g., `roblox-security-check` on ad-hoc changes).

### 7.4 Hooks

- **`hooks/session-start`** — detects Roblox project (presence of `default.project.json` or `wally.toml`), prints one-line notice with MCP connection status, reminds agent of tier classification rule.
- **`hooks/pre-commit`** — installed into project's `.git/hooks/` by scaffolding/adopt skills. Runs Selene, StyLua `--check`, gitleaks, Lune tests. Blocks commit on failure. `--no-verify` bypass triggers loud warning.
- **`hooks/pre-push`** — runs gitleaks full-history scan on new commits, runs Lune test suite.

### 7.5 Templates

**`templates/game/`** — full Roblox game scaffold:
```
default.project.json, wally.toml, selene.toml, stylua.toml, rokit.toml
.gitignore, .gitattributes (LF endings, *.rbxl* marked binary + LFS optional)
.github/
├── workflows/ci.yml                    # Selene + StyLua --check + Lune tests + coverage gate
├── workflows/release.yml               # tag-driven release workflow
├── CODEOWNERS                          # require review for src/, tests/, .github/
├── pull_request_template.md            # tier confirmation checklist
├── dependabot.yml                      # monitors GitHub Actions, not Wally (no Dependabot support yet)
└── ISSUE_TEMPLATE/{bug,feature,security}.md
.vscode/{settings.json, extensions.json}
docs/branch-protection.md               # how to configure on GitHub
src/{client,server,shared}/init.*.luau  # strict Luau scaffolded
tests/{jest.config.luau, shared.spec.luau}
CHANGELOG.md (Keep-a-Changelog), CONTRIBUTING.md, SECURITY.md, CODE_OF_CONDUCT.md, LICENSE, README.md
```

**`templates/library/`** — Wally-publishable module:
```
Minimal default.project.json (for test-build only)
wally.toml with scope/name/version/registry
selene.toml, stylua.toml, rokit.toml
.github/workflows/
├── ci.yml                               # matrix: Luau versions
└── publish.yml                          # wally publish on tag
src/init.luau, tests/*.spec.luau
CHANGELOG.md, README.md, LICENSE, SECURITY.md
```

## 8. Data flow

### 8.1 `/roblox-feature` end-to-end

```
User: /roblox-feature "add double-jump to character"
        │
        ▼
┌─────────────────────────┐
│ roblox-feature-workflow │  (orchestrator)
└──────────┬──────────────┘
           ▼
    Project initialized?  ──no──► scaffolding-roblox-project ──┐
           │ yes                                                │
           ▼◄───────────────────────────────────────────────────┘
    reading-roblox-state (MCP)
           │  reads: file tree, relevant script sources, selection,
           │         tagged instances, runtime via get_playtest_output
           ▼
    Classify work tier (Tier 1 pure / Tier 2 service / Tier 3 visual)
           │
    ┌──────┴────────────────────────────┐
    ▼ Tier 1 or 2                        ▼ Tier 3 (visual/3D/physics/UI layout)
  luau-tdd                           verifying-visual-tier
  (test → Lune or Studio-via-MCP     (STOP — AI gives playtest checklist,
   → fail → impl → pass → refactor)   waits for timestamped confirmation)
    │                                      │
    └────────────┬─────────────────────────┘
                 ▼
       roblox-security-check
       (Selene + Roblox rule pack + StyLua --check + strict Luau + gitleaks)
                 │
                 ▼  (if 3D-touching diff detected and visual gate not yet run)
       verifying-visual-tier
                 │
                 ▼
       roblox-commit-flow
        ├─ Conventional Commit
        ├─ git push
        ├─ gh pr create (body = concatenated compliance artifacts)
        ├─ dispatch luau-code-reviewer
        └─ watch CI (poll, don't auto-merge)
                 │
                 ▼
              [DONE]
```

### 8.2 Checkpoint model (compliance artifact)

Each stage emits a structured JSON log to `.roblox-superpowers/checkpoints/<run-id>/<stage>.json`. `roblox-commit-flow` concatenates these into the PR body as collapsible sections:

```markdown
## Checkpoint log (auto-generated)
<details><summary>Tests (Tier 1 + Tier 2)</summary>
- 7 tests added, 7 passing
- Lune run: 0.4s, 100% of new code covered
- Studio run (via MCP): 1.2s, 2 tests
</details>
<details><summary>Security</summary>
- Selene: 0 violations
- Roblox rule pack v1.3.0: 0 violations
- gitleaks: 0 leaks found
- Strict Luau: pass
</details>
<details><summary>Visual tier</summary>
- Required: yes (touched character animation)
- Human verification: "Tested double-jump in Studio, height and timing correct" (2026-04-16 15:12 GMT+7, @user)
</details>
```

This provides an audit trail that scales with team size and review volume.

### 8.3 Failure modes & recovery

| Failure | Behavior |
|---|---|
| MCP not connected | Fail fast with install/enable instructions |
| Lune not installed | Tell user to install via Rokit, link to install docs |
| Test fails N=3 times | Stop, dump test output, ask human |
| Selene auto-fixable violation | Apply fix, re-run |
| Selene non-fixable violation | Surface to human; never silently bypass |
| gitleaks hit | **HARD STOP** — do not push; user must resolve |
| CI fails on GitHub | Report, suggest `/roblox-feature --fix <ci-error>` |
| Visual tier asked twice in same run | De-dupe if human already confirmed |
| Rojo not syncing / Studio disconnected | Detect via MCP ping, tell human to reconnect |

## 9. Rules files

Top-level `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` all contain the same core rules, adapted to each agent's language:

```markdown
# roblox-superpowers rules

## Mandatory
1. Use /roblox-feature or roblox-feature-workflow for any feature/bugfix.
2. Classify every change as Tier 1 (pure), Tier 2 (service-dependent), or Tier 3 (visual).
   When uncertain, ask the human.
3. Tier 3 changes REQUIRE human playtest confirmation before commit. No exceptions.
4. Never edit scripts in Studio via MCP. Rojo is the single source of truth for scripts.
5. Strict Luau (--!strict) on all new modules.
6. Conventional Commits required.
7. Never bypass git hooks (--no-verify) without explicit human approval.

## MCP permissions
- Inspector edition (read-only): safe for all engineers.
- Standard edition: maintainers only; even then, never edits scripts.
```

## 10. MCP permission & security model

Documented in `SECURITY.md` of the plugin and copied into scaffolded/adopted project `SECURITY.md`:

| Role | MCP Edition | Notes |
|---|---|---|
| All engineers | **Inspector (read-only)** | Safe default. 21 tools including playtest control. |
| Tech leads / maintainers | Standard | Still must NOT edit scripts via MCP — Rojo owns scripts. |
| CI | None | CI runs Lune only; never connects to Studio. |

The plugin README includes a provisioning guide for studio admins.

## 11. Testing strategy (for the plugin itself)

The plugin is tested using skill-testing subagents (`superpowers:writing-skills` convention):
- Each skill has a `tests/` subdirectory with subagent-driven scenarios.
- Template scaffolds are tested by running them end-to-end in a temp dir and asserting the resulting tree + CI passes.
- The orchestrator is tested with mocked sub-skill outputs to verify handoff + checkpoint artifact generation.
- Cross-agent compatibility is spot-checked manually on each supported agent before a release.

## 12. Release workflow (for the plugin itself)

- Semantic Versioning.
- CHANGELOG kept in Keep-a-Changelog format.
- GitHub Actions release workflow:
  - Triggered on `v*` tag push.
  - Runs full plugin self-test suite.
  - Publishes release on GitHub with CHANGELOG section as release notes.
  - Future: publish to a plugin registry once one exists.

## 13. Open questions & future work (v1.1+)

- **MiniMax skill-loading specifics**: investigate during implementation, document in `references/minimax-adapter.md`. If MiniMax has a proprietary skill format, add a build step that cross-generates it.
- **DataStore migration skill**: deferred. Big teams have their own patterns; first-party support risks being opinionated in a way that doesn't fit.
- **Performance profiling skill**: deferred. Roblox MicroProfiler is Studio-only and MCP doesn't expose it.
- **Auto-docstring generation**: deferred. Nice-to-have.
- **Wally security advisory DB integration**: deferred until the Wally ecosystem has a mature advisory feed.
- **Roblox Open Cloud API integration**: deferred. Could enable DataStore snapshots, asset uploads, etc. from the skill layer.

## 14. Decision log (from brainstorming)

| # | Decision |
|---|---|
| 1 | Standalone plugin repo `roblox-superpowers`, extends superpowers as a dependency, public-release path. |
| 2 | Stack: Rojo + Wally + Rokit + Lune + Selene + StyLua + Jest-Lua + gitleaks. |
| 3 | Tiered testing: Jest-Lua in Lune (Tier 1, fast), in Studio via MCP (Tier 2, service-dependent), human playtest (Tier 3, visual — AI refuses to claim success). |
| 4 | Claude Code primary, MiniMax via `AGENTS.md` fallback, Gemini via `GEMINI.md`. |
| 5 | Scaffold project, assume user has CLI toolchain installed (guide to Rokit). |
| 6 | Security = Selene + Roblox rule pack + StyLua --check + gitleaks + strict Luau check. |
| 7 | MCP = Inspector edition read-only + `execute_luau` as REPL. Rojo owns persistent writes. |
| 8 | Team workflow: Conventional Commits → push → PR with compliance artifact body → `luau-code-reviewer` agent → CI gates merge. |
| 9 | Scaffold supports both game and library project types. |
| 10 | Target persona: professional Roblox studio dev team. |
| 11 | Architecture: hybrid orchestrator (`roblox-feature-workflow`) + discrete stage skills. Slash commands for common entry points. |
