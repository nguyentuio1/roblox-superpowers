---
name: roblox-security-check
description: Run lint + security checks on a Roblox project — Selene, StyLua --check, gitleaks, strict-Luau annotation scan. Emits JSON report to .roblox-superpowers/checkpoints/. Invoke before commit.
---

# roblox-security-check

## When to invoke

- After `luau-tdd` green-passes.
- Before `roblox-commit-flow`.
- On demand, when user asks "check security" or "lint".

## What it runs

| Tool | Purpose | Hard-stop on failure? |
|---|---|---|
| Selene | Lint (+ Roblox security rule pack once task 014 lands) | Yes |
| StyLua `--check` | Formatting | Yes (auto-fixable; suggest `stylua src/`) |
| gitleaks | Secret scan in working tree and staged diff | **Yes — hard stop, never push** |
| Strict-Luau scan | Every `.luau` / `.lua` under `src/` starts with `--!strict` | Yes |

## How to invoke

```bash
lune run skills/roblox-security-check/scripts/run.luau src
```

The script exits 0 on full pass, 1 on any failure, and writes a JSON report to `.roblox-superpowers/checkpoints/latest/security.json`.

## Interpreting results

- **Selene failures**: most are auto-fixable. Run `selene src/` to see them individually.
- **StyLua failures**: run `stylua src/` to auto-format.
- **gitleaks hit**: **STOP.** Do not push. Investigate what leaked; rotate the secret; rewrite git history (`git filter-repo`) if already committed; only then continue.
- **Strict-Luau missing**: prepend `--!strict` to the listed files.

## Report format

```json
{
  "allPassed": false,
  "checks": [
    { "tool": "selene", "passed": true, "violations": 0, "output": "" },
    { "tool": "stylua", "passed": false, "violations": 1, "output": "..." },
    { "tool": "gitleaks", "passed": true, "violations": 0, "output": "" },
    { "tool": "strict-luau-scan", "passed": true, "violations": 0, "output": "" }
  ]
}
```

Downstream skills (e.g., `roblox-commit-flow`) read this JSON and embed relevant sections into the PR body.
