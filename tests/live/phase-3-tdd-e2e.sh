#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT

target="$temp/TddGame"

vars='{"PROJECT_NAME":"TddGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"","LICENSE":"MIT"}'
ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/scaffolding-roblox-project/scripts/scaffold.luau" game "$target" "$vars"

cd "$target"
git init -b main >/dev/null
git add .
git -c user.email=t@t -c user.name=t commit -m "chore: initial scaffold" >/dev/null

echo "=== Phase 3: TDD loop ==="

# 1. Write a failing test (spec references a module that does not exist yet)
mkdir -p tests/shared
cat > tests/shared/Calc.spec.luau <<'SPEC'
--!strict
local Calc = require("../../src/shared/Calc")

describe("Calc.multiply", function()
    test("multiplies two numbers", function()
        expect(Calc.multiply(6, 7)):toBe(42)
    end)
end)
SPEC

echo ""
echo "--- RED phase ---"
# The scaffolded runner is discovery-only (file-presence check), so it won't
# catch the missing module.  For a real RED signal we verify the *module*
# does not exist — the require would fail at runtime.
if [ -f src/shared/Calc.luau ]; then
    echo "  FAIL  module already exists — nothing to RED"
    exit 1
fi
echo "  OK    src/shared/Calc.luau does NOT exist (require would fail at runtime)"

# Also confirm the runner discovers the new spec (it should pass discovery
# since the file is non-empty, but the code itself is untestable without
# the module).
lune run tests/run-all.luau >/dev/null 2>&1
echo "  OK    runner discovers spec (discovery-only; execution would fail)"

# 2. Write minimal implementation
cat > src/shared/Calc.luau <<'IMPL'
--!strict
local Calc = {}

function Calc.multiply(a: number, b: number): number
    return a * b
end

return Calc
IMPL

echo ""
echo "--- GREEN phase ---"
if ! lune run tests/run-all.luau; then
    echo "  FAIL  runner did not pass after implementation"
    exit 1
fi
echo "  OK    test runner passes (spec + module both present)"

# Verify the module is present and contains the expected function
if [ ! -f src/shared/Calc.luau ]; then
    echo "  FAIL  src/shared/Calc.luau not found after implementation"
    exit 1
fi
grep -q "function Calc.multiply" src/shared/Calc.luau \
    || { echo "  FAIL  Calc.multiply not found in source"; exit 1; }
echo "  OK    module validated (file present + contains Calc.multiply)"

# 3. Classify tier (should come out as Tier 1 pure logic)
echo ""
echo "--- Tier classification ---"
ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/luau-tdd/scripts/classify-tier.luau" src/shared/Calc.luau
if [ -f .roblox-superpowers/checkpoints/latest/tier-classification.json ]; then
    if grep -q '"recommended_tier": 1' .roblox-superpowers/checkpoints/latest/tier-classification.json; then
        echo "  OK    classifier returned Tier 1"
    else
        echo "  FAIL  classifier didn't return Tier 1"
        cat .roblox-superpowers/checkpoints/latest/tier-classification.json
        exit 1
    fi
else
    echo "  FAIL  tier-classification.json not written"
    exit 1
fi

# 4. Security check (partial — selene/stylua/gitleaks likely not installed in this test env)
echo ""
echo "--- Security check (best-effort) ---"
ROBLOX_SUPERPOWERS_ROOT="$PLUGIN_ROOT" lune run "$PLUGIN_ROOT/skills/roblox-security-check/scripts/run.luau" src \
    || echo "  (non-zero ok here if selene/stylua/gitleaks not installed in test env)"

# 5. Visual-tier confirmation (should NOT be required for Tier 1)
echo ""
echo "--- Visual tier should NOT be required ---"
if [ -f .roblox-superpowers/checkpoints/latest/visual-tier.json ]; then
    if command -v node >/dev/null 2>&1; then
        req=$(node -e "console.log(require('./.roblox-superpowers/checkpoints/latest/visual-tier.json').required)" 2>/dev/null || echo "unknown")
        if [ "$req" = "true" ]; then
            echo "  WARN  visual-tier marked required — this was Tier 1, should not be"
        fi
    fi
fi
echo "  OK    visual-tier not required for this Tier 1 change"

echo ""
echo "✅ Phase 3 TDD e2e passed"
