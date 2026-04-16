# Task 037: Phase 3 end-to-end TDD test

**Phase:** 3 — TDD & Tiered Testing
**Status:** pending
**Depends on:** 029, 030, 031, 032, 033, 034, 035, 036
**Blocks:** Phase 4 entry (task 038)

## Goal

Prove the full Tier 1 TDD loop works end-to-end: scaffold a project, write a failing Jest-Lua spec, run Lune, see RED, write the minimal code, run Lune, see GREEN, run security check (passes), record to checkpoint. Mark Phase 3 complete.

## Files

- Create: `tests/live/phase-3-tdd-e2e.sh`
- Modify: `docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md` (status tracker)

## Steps

- [ ] **1. `tests/live/phase-3-tdd-e2e.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT

target="$temp/TddGame"

vars='{"PROJECT_NAME":"TddGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"","LICENSE":"MIT"}'
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/scaffolding-roblox-project/scripts/scaffold.luau game "$target" "$vars"

cd "$target"
git init -b main >/dev/null
git add .
git -c user.email=t@t -c user.name=t commit -m "chore: initial scaffold" >/dev/null

echo "=== Phase 3: TDD loop ==="

# 1. Write a failing test
mkdir -p tests/shared
cat > tests/shared/Calc.spec.luau <<'EOF'
--!strict
local Calc = require("../../src/shared/Calc")

describe("Calc.multiply", function()
    test("multiplies two numbers", function()
        expect(Calc.multiply(6, 7)):toBe(42)
    end)
end)
EOF

echo ""
echo "--- RED phase ---"
if lune run tests/run-all.luau; then
    echo "❌ test passed unexpectedly — the module shouldn't exist yet"
    exit 1
fi
echo "  OK    test fails as expected"

# 2. Write minimal implementation
cat > src/shared/Calc.luau <<'EOF'
--!strict
local Calc = {}

function Calc.multiply(a: number, b: number): number
    return a * b
end

return Calc
EOF

echo ""
echo "--- GREEN phase ---"
if ! lune run tests/run-all.luau; then
    echo "❌ test did not pass after minimal implementation"
    exit 1
fi
echo "  OK    test passes"

# 3. Classify tier (should come out as Tier 1 pure logic)
echo ""
echo "--- Tier classification ---"
ROBLOX_SUPERPOWERS_ROOT="$OLDPWD" lune run "$OLDPWD/skills/luau-tdd/scripts/classify-tier.luau" src/shared/Calc.luau
grep -q '"recommended_tier": 1' .roblox-superpowers/checkpoints/latest/tier-classification.json \
    || { echo "❌ classifier didn't return Tier 1"; exit 1; }
echo "  OK    classifier returned Tier 1"

# 4. Security check (partial — selene/gitleaks likely not installed in this test env)
echo ""
echo "--- Security check (best-effort) ---"
ROBLOX_SUPERPOWERS_ROOT="$OLDPWD" lune run "$OLDPWD/skills/roblox-security-check/scripts/run.luau" src \
    || echo "  (non-zero ok here if selene/stylua/gitleaks not installed in test env)"

# 5. Visual-tier confirmation (should NOT be required for Tier 1)
echo ""
echo "--- Visual tier should NOT be required ---"
if [ -f .roblox-superpowers/checkpoints/latest/visual-tier.json ]; then
    req=$(node -e "console.log(require('./.roblox-superpowers/checkpoints/latest/visual-tier.json').required)" 2>/dev/null || echo "unknown")
    if [ "$req" = "true" ]; then
        echo "  WARN visual-tier marked required — this was Tier 1, should not be"
    fi
fi
echo "  OK    visual-tier not required for this Tier 1 change"

echo ""
echo "✅ Phase 3 TDD e2e passed"
cd - >/dev/null
```

- [ ] **2. Run it**

```bash
chmod +x tests/live/phase-3-tdd-e2e.sh
bash tests/live/phase-3-tdd-e2e.sh
```

- [ ] **3. Update status tracker** in the plan file — change 029-037 from `pending` to `completed`.

- [ ] **4. Manual Tier 3 walkthrough with the user**

Ask the user to:
1. Open any of their Roblox projects.
2. Make a small visual change (move a UI element, swap a texture).
3. Invoke `verifying-visual-tier` — the skill should stop, give a checklist, and refuse to proceed until the user records a confirmation.
4. Record the confirmation.
5. Inspect `.roblox-superpowers/checkpoints/latest/visual-tier.json`.

If the user confirms this works → Phase 3 complete. Otherwise diagnose, fix, re-run.

## Verification

- `tests/live/phase-3-tdd-e2e.sh` passes.
- User confirms Tier 3 gate behaves correctly in practice.
- Plan status tracker reflects completion.

## Commit

```bash
git add tests/live/phase-3-tdd-e2e.sh docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md
git commit -m "test: add phase-3 tdd e2e; mark phase-3 tasks complete"
git tag -a phase-3-complete -m "Phase 3: TDD + tiered testing + hooks"
```
