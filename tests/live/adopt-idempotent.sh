#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/ExistingGame"
mkdir -p "$target/src/server"

# Simulate an existing minimal Roblox project
cat > "$target/default.project.json" <<'EOF'
{"name":"ExistingGame","tree":{"$className":"DataModel","ServerScriptService":{"$className":"ServerScriptService","Server":{"$path":"src/server"}}}}
EOF
cat > "$target/src/server/init.server.luau" <<'EOF'
--!strict
print("existing code")
EOF

vars='{"PROJECT_NAME":"ExistingGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"","LICENSE":"MIT","KIND":"game"}'

echo "=== First adopt (dry-run) ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars"

echo ""
echo "=== First adopt (apply) ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars" -- --apply

# Existing files must be untouched
if ! grep -q 'print("existing code")' "$target/src/server/init.server.luau"; then
    echo "FAIL: existing server script was overwritten"; exit 1
fi
echo "  OK    Existing server script untouched"

# Snapshot after first apply
snapshot1=$(find "$target" -type f ! -path '*/.git/*' -exec sha256sum {} \; | sort)

echo ""
echo "=== Second adopt (apply — should be no-op) ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars" -- --apply

snapshot2=$(find "$target" -type f ! -path '*/.git/*' -exec sha256sum {} \; | sort)

if [ "$snapshot1" != "$snapshot2" ]; then
    echo "FAIL: second adopt modified the tree:"
    diff <(echo "$snapshot1") <(echo "$snapshot2") || true
    exit 1
fi
echo "  OK    Second adopt was a no-op (idempotent)"

echo ""
echo "✅ Idempotency test passed"
