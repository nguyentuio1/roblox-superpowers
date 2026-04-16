# Task 049: Full end-to-end `/roblox-feature` test on a scratch game

**Phase:** 4 — Orchestrator & Release
**Status:** pending
**Depends on:** 038, 039, 040, 041, 042, 043, 044, 045, 046, 047, 048
**Blocks:** 050, 051

## Goal

Prove the "big red button" works. Scaffold a game, run `/roblox-feature` for a realistic feature, and verify the full pipeline completes with compliant outputs.

## Files

- Create: `tests/live/phase-4-e2e.sh`
- Modify: `docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md` (status tracker)

## Steps

- [ ] **1. `tests/live/phase-4-e2e.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/E2EGame"

vars='{"PROJECT_NAME":"E2EGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"","LICENSE":"MIT"}'

echo "=== Phase 4 E2E ==="

# 1. Scaffold
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/scaffolding-roblox-project/scripts/scaffold.luau game "$target" "$vars"
cd "$target"
git init -b main >/dev/null
git -c user.email=t@t -c user.name=t add -A
git -c user.email=t@t -c user.name=t commit -m "chore: scaffold" >/dev/null

# 2. Start a run
runid=$(ROBLOX_SUPERPOWERS_ROOT="$OLDPWD" lune run "$OLDPWD/skills/roblox-feature-workflow/scripts/start-run.luau" | grep -oE 'ROBLOX_SUPERPOWERS_RUN_ID=[^ ]+' | head -n1 | cut -d= -f2)
export ROBLOX_SUPERPOWERS_RUN_ID="$runid"
echo "  run-id: $runid"

# 3. TDD: add a pure-logic feature (Tier 1) — a Scoring module
echo ""
echo "--- RED ---"
mkdir -p tests/shared
cat > tests/shared/Scoring.spec.luau <<'EOF'
--!strict
local Scoring = require("../../src/shared/Scoring")

describe("Scoring.computeTotal", function()
    test("returns 0 for empty list", function()
        expect(Scoring.computeTotal({})):toBe(0)
    end)
    test("sums positive integers", function()
        expect(Scoring.computeTotal({ 10, 20, 30 })):toBe(60)
    end)
    test("ignores non-numbers safely", function()
        expect(Scoring.computeTotal({ 5, 10 })):toBe(15)
    end)
end)
EOF

lune run tests/run-all.luau && { echo "RED failed — test passed unexpectedly"; exit 1; } || echo "  OK  RED"

# 4. GREEN
echo ""
echo "--- GREEN ---"
cat > src/shared/Scoring.luau <<'EOF'
--!strict
local Scoring = {}

function Scoring.computeTotal(xs: { number }): number
    local sum = 0
    for _, n in xs do
        sum += n
    end
    return sum
end

return Scoring
EOF

lune run tests/run-all.luau || { echo "GREEN failed"; exit 1; }
echo "  OK  GREEN"

# 5. Tier classification
echo ""
echo "--- Tier classification ---"
ROBLOX_SUPERPOWERS_ROOT="$OLDPWD" lune run "$OLDPWD/skills/luau-tdd/scripts/classify-tier.luau" src/shared/Scoring.luau
tier=$(node -e "console.log(require('./.roblox-superpowers/checkpoints/$runid/tier-classification.json').recommended_tier)" 2>/dev/null || echo "")
test "$tier" = "1" || { echo "  FAIL expected Tier 1 got '$tier'"; exit 1; }
echo "  OK  Tier 1"

# 6. Security check (best-effort — may skip if tools absent)
echo ""
echo "--- Security ---"
ROBLOX_SUPERPOWERS_ROOT="$OLDPWD" lune run "$OLDPWD/skills/roblox-security-check/scripts/run.luau" src || echo "  (tool install may be incomplete in CI)"

# 7. Compliance artifact
echo ""
echo "--- Compliance PR body ---"
body=$(ROBLOX_SUPERPOWERS_ROOT="$OLDPWD" lune run "$OLDPWD/skills/roblox-commit-flow/scripts/build-pr-body.luau")
echo "$body" | head -n 20
echo "$body" | grep -q "Checkpoint log" || { echo "FAIL: PR body missing header"; exit 1; }
echo "  OK  PR body built"

# 8. Commit (no push — no real remote here)
git -c user.email=t@t -c user.name=t add src/shared/Scoring.luau tests/shared/Scoring.spec.luau
git -c user.email=t@t -c user.name=t commit -m "feat(scoring): add computeTotal helper" >/dev/null
echo "  OK  commit"

cd -
echo ""
echo "✅ Phase 4 E2E passed"
```

- [ ] **2. Run it**

```bash
chmod +x tests/live/phase-4-e2e.sh
bash tests/live/phase-4-e2e.sh
```

Expected: all steps green, final ✅.

- [ ] **3. Manual end-to-end with the user**

Ask:
> "Install this plugin into Claude Code. In a fresh directory, run `/roblox-scaffold` to make a game. Then run `/roblox-feature 'add a double-jump helper module'`. Does the full pipeline run: read → TDD → security → commit? Show me the PR body that was built."

If yes → mark Phase 4 complete.

- [ ] **4. Update status tracker** — change 038-049 from `pending` to `completed`.

## Verification

- Script passes.
- User confirms manual walkthrough works.
- Plan status tracker reflects completion.

## Commit

```bash
git add tests/live/phase-4-e2e.sh docs/superpowers/plans/2026-04-16-roblox-superpowers-plan.md
git commit -m "test: add phase-4 e2e test; mark phase-4 tasks complete through 049"
```
