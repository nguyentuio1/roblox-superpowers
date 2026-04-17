#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/PartialProject"
mkdir -p "$target"

# Seed with SOME of the artifacts — selene.toml + wally.toml present, everything else missing
cat > "$target/default.project.json" <<'EOF'
{"name":"PartialProject","tree":{"$className":"DataModel"}}
EOF

cat > "$target/selene.toml" <<'EOF'
# Custom selene config the user already wrote
std = "roblox"
[config]
unused_variable = "warn"
EOF

cat > "$target/wally.toml" <<'EOF'
[package]
name = "myorg/PartialProject"
version = "0.2.0"
EOF

vars='{"PROJECT_NAME":"PartialProject","WALLY_SCOPE":"myorg","AUTHOR":"Jane","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"","LICENSE":"MIT","KIND":"game"}'

echo "=== Partial adopt (apply) ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars" -- --apply

# User's selene.toml must be preserved
if ! grep -q 'unused_variable = "warn"' "$target/selene.toml"; then
    echo "FAIL: user's selene.toml was overwritten"; exit 1
fi
echo "  OK    User's selene.toml preserved"

# User's wally.toml version preserved (version 0.2.0 not template's 0.1.0)
if ! grep -q 'version = "0.2.0"' "$target/wally.toml"; then
    echo "FAIL: user's wally.toml was overwritten"; exit 1
fi
echo "  OK    User's wally.toml preserved"

# But missing pieces were added
for f in stylua.toml rokit.toml README.md CHANGELOG.md SECURITY.md .github/workflows/ci.yml; do
    if [ ! -f "$target/$f" ]; then
        echo "FAIL: $f was not added"; exit 1
    fi
    echo "  OK    Added $f"
done

echo ""
echo "✅ Partial-adoption test passed"
