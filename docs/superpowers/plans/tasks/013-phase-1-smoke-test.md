# Task 013: Phase 1 end-to-end smoke test

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 002, 003, 004, 005, 006, 007, 008, 009, 010, 011, 012
**Blocks:** Phase 2 entry (task 014)

## Goal

Prove Phase 1 as a whole works: plugin installs/loads, all four skills' structures are intact, session-start fires, security-check runs, commit-flow composes messages. Mark Phase 1 complete in the plan status tracker.

## Files

- Create: `tests/live/phase-1-smoke.sh`
- Modify: `docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md` (status tracker)

## Steps

- [ ] **1. Create `tests/live/phase-1-smoke.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "=== Phase 1 smoke test ==="

fail=0
pass() { echo "  PASS  $1"; }
fail_() { echo "  FAIL  $1 — $2"; fail=1; }

# 1. Manifests parse
for f in package.json plugin.json hooks/hooks.json; do
    if node -e "JSON.parse(require('fs').readFileSync('$f','utf8'))" 2>/dev/null; then
        pass "manifest $f parses"
    else
        fail_ "manifest $f parses" "JSON parse failed"
    fi
done

# 2. Required top-level files present
for f in README.md LICENSE CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md CLAUDE.md AGENTS.md GEMINI.md; do
    if [ -f "$f" ]; then
        pass "top-level $f"
    else
        fail_ "top-level $f" "missing"
    fi
done

# 3. All four Phase-1 skills have SKILL.md / AGENTS.md / GEMINI.md
for skill in using-roblox-superpowers reading-roblox-state roblox-security-check roblox-commit-flow; do
    for face in SKILL.md AGENTS.md GEMINI.md; do
        if [ -f "skills/$skill/$face" ]; then
            pass "skill $skill/$face"
        else
            fail_ "skill $skill/$face" "missing"
        fi
    done
done

# 4. References present
for f in references/copilot-tools.md references/codex-tools.md references/minimax-tools.md; do
    if [ -f "$f" ]; then
        pass "$f"
    else
        fail_ "$f" "missing"
    fi
done

# 5. Session-start hook executable
if [ -x "hooks/session-start/detect-roblox.sh" ]; then
    pass "hooks/session-start/detect-roblox.sh executable"
else
    fail_ "hooks/session-start/detect-roblox.sh" "not executable"
fi

# 6. Lune harness passes all scenarios
if command -v lune >/dev/null 2>&1; then
    if lune run tests/run-all.luau; then
        pass "lune harness runs clean"
    else
        fail_ "lune harness" "non-zero exit"
    fi
else
    echo "  SKIP  lune not installed (run manually after rokit install)"
fi

# 7. Plugin CI workflow YAML parses
if command -v python >/dev/null 2>&1; then
    python -c "import yaml; yaml.safe_load(open('.github/workflows/plugin-ci.yml'))" 2>/dev/null \
        && pass "plugin-ci.yml parses" \
        || fail_ "plugin-ci.yml" "YAML parse failed"
fi

# 8. compose-commit script sanity
if command -v lune >/dev/null 2>&1; then
    out=$(lune run skills/roblox-commit-flow/scripts/compose-commit.luau feat tdd "add config")
    if [ "$out" = "feat(tdd): add config" ]; then
        pass "compose-commit happy path"
    else
        fail_ "compose-commit happy path" "got: $out"
    fi
fi

echo ""
if [ $fail -eq 0 ]; then
    echo "✅ Phase 1 smoke: all checks passed"
    exit 0
else
    echo "❌ Phase 1 smoke: failures detected"
    exit 1
fi
```

Make executable:

```bash
chmod +x tests/live/phase-1-smoke.sh
```

- [ ] **2. Run it**

```bash
bash tests/live/phase-1-smoke.sh
```

Expected: all PASS lines, no FAILs, exit 0.

- [ ] **3. If any FAIL, fix the offending task, re-run** (do NOT mark Phase 1 complete until green).

- [ ] **4. Update `docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md` status tracker**

Change lines 001-013 from `pending` to `completed`. Leave 014 onward as `pending`.

- [ ] **5. Manual Claude Code check** (human-in-the-loop — ask the user)

Ask the human:
> "Install this plugin into Claude Code and run `/help` (or list skills). Do you see `using-roblox-superpowers`, `reading-roblox-state`, `roblox-security-check`, `roblox-commit-flow` listed? Does the session-start hook print the notice when you open a Roblox project?"

If the human says yes → Phase 1 complete.
If no → diagnose, fix, re-run.

## Verification

- `tests/live/phase-1-smoke.sh` exits 0.
- Human confirms plugin loads and session-start fires.
- Plan status tracker shows tasks 001-013 as `completed`.

## Commit

```bash
git add tests/live/phase-1-smoke.sh docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md
git commit -m "test: add phase-1 smoke test; mark phase-1 tasks complete"
git tag -a phase-1-complete -m "Phase 1: foundation + minimal viable workflow"
```
