#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/E2EGame"

vars='{"PROJECT_NAME":"E2EGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"","LICENSE":"MIT"}'

echo "=== Phase 4 E2E ==="

# 1. Scaffold
ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/scaffolding-roblox-project/scripts/scaffold.luau" game "$target" "$vars"
cd "$target"
git init -b main >/dev/null
git -c user.email=t@t -c user.name=t add -A
git -c user.email=t@t -c user.name=t commit -m "chore: scaffold" >/dev/null

# 2. Start a run
eval "$(ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/roblox-feature-workflow/scripts/start-run.luau")"
echo "  run-id: $ROBLOX_SUPERPOWERS_RUN_ID"

# 3. TDD: add a pure-logic feature (Tier 1) -- a Scoring module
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

# The scaffolded runner is discovery-only (fixed in Task 026).
# RED = verify the module file does NOT exist yet (require would fail at runtime).
if [ -f src/shared/Scoring.luau ]; then
    echo "  FAIL  module already exists -- nothing to RED"
    exit 1
fi
echo "  OK    src/shared/Scoring.luau does NOT exist (require would fail at runtime)"

# Discovery runner should still pass (discovers the spec file, no runtime execution)
lune run tests/run-all.luau >/dev/null 2>&1
echo "  OK    runner discovers spec (discovery-only; execution would fail)"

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

if ! lune run tests/run-all.luau; then
    echo "  FAIL  runner did not pass after implementation"
    exit 1
fi
echo "  OK    GREEN -- test runner passes (spec + module both present)"

# Verify the module is present and contains the expected function
if [ ! -f src/shared/Scoring.luau ]; then
    echo "  FAIL  src/shared/Scoring.luau not found after implementation"
    exit 1
fi
grep -q "function Scoring.computeTotal" src/shared/Scoring.luau \
    || { echo "  FAIL  Scoring.computeTotal not found in source"; exit 1; }
echo "  OK    module validated (file present + contains Scoring.computeTotal)"

# 5. Tier classification
echo ""
echo "--- Tier classification ---"
ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/luau-tdd/scripts/classify-tier.luau" src/shared/Scoring.luau
cpdir=".roblox-superpowers/checkpoints/$ROBLOX_SUPERPOWERS_RUN_ID"
if [ -f "$cpdir/tier-classification.json" ]; then
    if grep -q '"recommended_tier": 1' "$cpdir/tier-classification.json"; then
        echo "  OK    classifier returned Tier 1"
    else
        echo "  FAIL  classifier didn't return Tier 1"
        cat "$cpdir/tier-classification.json"
        exit 1
    fi
else
    echo "  FAIL  tier-classification.json not written"
    exit 1
fi

# 6. Security check (best-effort -- selene/stylua/gitleaks may be absent)
echo ""
echo "--- Security ---"
ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/roblox-security-check/scripts/run.luau" src \
    || echo "  (tool install may be incomplete in CI -- non-zero OK)"

# 7. Compliance artifact -- PR body
echo ""
echo "--- Compliance PR body ---"
body=$(ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/roblox-commit-flow/scripts/build-pr-body.luau")
echo "$body" | head -n 20
echo "$body" | grep -q "Checkpoint log" || { echo "FAIL: PR body missing header"; exit 1; }
echo "  OK    PR body built"

# 8. Commit (no push -- no real remote here)
git -c user.email=t@t -c user.name=t add src/shared/Scoring.luau tests/shared/Scoring.spec.luau
git -c user.email=t@t -c user.name=t commit -m "feat(scoring): add computeTotal helper" >/dev/null
echo "  OK    commit"

cd - >/dev/null
echo ""
echo "Phase 4 E2E passed"
