# Task 008: Skill `reading-roblox-state`

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001, 006
**Blocks:** 013, 042

## Goal

A skill that tells the agent how to drive `robloxstudio-mcp` read tools to gather context from Studio.

## Files

- Create: `skills/reading-roblox-state/SKILL.md`
- Create: `skills/reading-roblox-state/AGENTS.md`
- Create: `skills/reading-roblox-state/GEMINI.md`
- Create: `tests/fixtures/reading-roblox-state-basic.json`

## Steps

- [ ] **1. Write the failing test**

`tests/fixtures/reading-roblox-state-basic.json`:

```json
{
  "skill": "reading-roblox-state",
  "scenario": "skill structure exists",
  "input": {},
  "expected": { "skill_invoked": "reading-roblox-state" }
}
```

- [ ] **2. Verify it fails**

```bash
lune run tests/run-all.luau
```

Expected: `FAIL  reading-roblox-state / skill structure exists — skill directory missing: skills/reading-roblox-state`.

- [ ] **3. Create `skills/reading-roblox-state/SKILL.md`**

```markdown
---
name: reading-roblox-state
description: Drive robloxstudio-mcp read tools to gather context — file tree, script source, instance properties, selection, playtest output. Use whenever you need to understand current Studio state before writing code.
---

# Reading Roblox state

## When to invoke

- Before implementing any feature that depends on existing code.
- When the user says "what's in …", "show me …", "inspect …".
- As the first stage of `roblox-feature-workflow`.
- Before classifying a change's tier — the current code tells you whether the touchpoint is Tier 1/2/3.

## Prerequisites

1. robloxstudio-mcp plugin installed in Roblox Studio and "Connected" indicator green.
2. Experience has "Allow HTTP Requests" enabled.
3. Studio is open on the target place / project.

Ping the MCP server first. If unreachable, stop and tell the human how to fix it.

## Available read tools (Inspector edition — 21 tools)

| Tool | Use for |
|---|---|
| `get_file_tree` | Full instance hierarchy overview |
| `search_files` | Find scripts/instances by name |
| `get_place_info` | Place metadata (ID, name, version) |
| `get_services` | List DataModel services |
| `search_objects` | Find by class or predicate |
| `get_instance_properties` | All props of one instance |
| `get_instance_children` | Direct children list |
| `search_by_property` | Find by property value |
| `get_class_info` | API metadata for a class |
| `get_project_structure` | Rojo-aligned project tree |
| `mass_get_property` | Bulk prop read across many instances |
| `get_script_source` | Read a script's source |
| `grep_scripts` | Regex search across all scripts |
| `get_attribute` / `get_attributes` | Read Attributes |
| `get_tags` / `get_tagged` | CollectionService tag queries |
| `get_selection` | What the developer has selected |
| `start_playtest` / `stop_playtest` / `get_playtest_output` | Drive a playtest and collect output |
| `execute_luau` | REPL — evaluate a snippet in Studio and return the result. **Transient only**, never use for persistent state changes. |

## Recommended reading pattern

1. **Scope:** ask the human what area they're working on, or use `get_selection`.
2. **Tree:** `get_project_structure` for a Rojo-aligned overview OR `get_file_tree` for raw DataModel.
3. **Code:** `get_script_source` for each relevant script, or `grep_scripts` for keyword search.
4. **State:** `get_instance_properties` / `get_attributes` / `get_tagged` as needed.
5. **Runtime:** If behavior is in question, `start_playtest` → wait → `get_playtest_output` → `stop_playtest`.

Always echo back what you read to the human in a brief summary before acting on it.

## Do not

- **Do not use write tools.** Even if the MCP edition is Standard, writes to scripts bypass Rojo and cause drift. Use Rojo (edit the `.luau` file locally) for persistent script changes.
- **Do not `execute_luau`** snippets that mutate persistent state (scripts, DataStore writes, object creation intended to persist). Use it only for read-only eval.
- **Do not** skip the MCP connection check — downstream skills assume state is fresh.
```

- [ ] **4. Create `skills/reading-roblox-state/AGENTS.md`**

Same body as SKILL.md with frontmatter:

```markdown
---
name: reading-roblox-state
description: Agent-neutral — drive robloxstudio-mcp read tools to gather Studio context.
---
```

*(Implementer: copy SKILL.md body, frontmatter only differs.)*

- [ ] **5. Create `skills/reading-roblox-state/GEMINI.md`**

Same content, frontmatter:

```markdown
---
name: reading-roblox-state
description: Gemini CLI — drive robloxstudio-mcp read tools to gather Studio context.
---
```

- [ ] **6. Re-run harness**

```bash
lune run tests/run-all.luau
```

Expected: 2 PASS, 0 FAIL.

## Verification

- Directory + 3 doc files exist.
- Harness passes both scenarios.

## Commit

```bash
git add skills/reading-roblox-state/ tests/fixtures/reading-roblox-state-basic.json
git commit -m "feat(skill): add reading-roblox-state — MCP read-tool driver"
```
