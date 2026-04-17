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
