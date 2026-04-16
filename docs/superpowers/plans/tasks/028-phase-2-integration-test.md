# Task 028: Phase 2 end-to-end integration test

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 024, 025, 026, 027
**Blocks:** Phase 3 entry (029)

## Goal

Run every Phase 2 test together, confirm the plugin can create and retrofit Roblox projects reliably. Mark Phase 2 complete.

## Files

- Create: `tests/live/phase-2-integration.sh`
- Modify: `docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md` (status tracker)

## Steps

- [ ] **1. `tests/live/phase-2-integration.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "=== Phase 2 integration: scaffolding + adoption ==="

fail=0
run() {
    echo ""
    echo "--- $1 ---"
    if bash "$1"; then
        echo "✅ $1 passed"
    else
        echo "❌ $1 FAILED"
        fail=1
    fi
}

run tests/live/scaffold-game.sh
run tests/live/scaffold-library.sh
run tests/live/adopt-idempotent.sh
run tests/live/adopt-partial.sh

# Also re-run the Lune harness to catch regressions from Phase 1
echo ""
echo "--- Lune harness (all scenarios) ---"
if lune run tests/run-all.luau; then
    echo "✅ Harness clean"
else
    echo "❌ Harness failed"
    fail=1
fi

echo ""
if [ $fail -eq 0 ]; then
    echo "✅ Phase 2 integration: all green"
    exit 0
else
    echo "❌ Phase 2 integration: failures detected"
    exit 1
fi
```

- [ ] **2. Make executable and run**

```bash
chmod +x tests/live/phase-2-integration.sh
bash tests/live/phase-2-integration.sh
```

Expected: ✅ at the end.

- [ ] **3. Update status tracker** in `docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md`

Change lines 014-028 from `pending` to `completed`.

- [ ] **4. Manual verification** with the user:

Ask:
> "Install this plugin into Claude Code, then run `/roblox-scaffold` in a new empty directory. Does it produce a working game? Try `rojo serve` and open it in Studio. Does the scaffolded test suite pass with `lune run tests/run-all.luau`?"

If yes → Phase 2 complete. If no → diagnose, fix, re-run.

## Verification

- All four Phase 2 live tests green.
- User confirms scaffold works in Studio.
- Plan status tracker reflects completion.

## Commit

```bash
git add tests/live/phase-2-integration.sh docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md
git commit -m "test: add phase-2 integration test; mark phase-2 tasks complete"
git tag -a phase-2-complete -m "Phase 2: scaffolding + adoption"
```
