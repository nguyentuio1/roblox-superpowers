# Plugin self-tests

Run all self-tests:

```bash
lune run tests/run-all.luau
```

## Scenario format

Place JSON scenario files under `tests/fixtures/`. Each file:

```json
{
  "skill": "<skill-name>",
  "scenario": "<short description>",
  "input": { ... },
  "expected": { "skill_invoked": "<name>" }
}
```

The harness verifies skill structure (SKILL.md / AGENTS.md / GEMINI.md present) today. Live subagent-dispatch testing runs in CI with access to the agent runtime and is tracked in `tests/live/`.
