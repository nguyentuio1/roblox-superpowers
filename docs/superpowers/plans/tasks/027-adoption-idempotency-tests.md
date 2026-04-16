# Task 027: Adoption idempotency tests

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 025
**Blocks:** 028

## Goal

Prove `adopting-roblox-superpowers` is:
1. Non-destructive (doesn't overwrite existing files).
2. Idempotent (second run with no intervening changes = zero diff).
3. Correctly handles partial adoption (some files already present, others missing).

## Files

- Create: `tests/live/adopt-idempotent.sh`
- Create: `tests/live/adopt-partial.sh`

## Steps

- [ ] **1. `tests/live/adopt-idempotent.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/ExistingGame"
mkdir -p "$target/src/server"

# Simulate an existing minimal Roblox project
cat > "$target/default.project.json" <<EOF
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
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars" --apply

# Existing files must be untouched
if ! grep -q 'print("existing code")' "$target/src/server/init.server.luau"; then
    echo "FAIL: existing server script was overwritten"; exit 1
fi
echo "  OK    Existing server script untouched"

# Snapshot after first apply
snapshot1=$(find "$target" -type f ! -path '*/.git/*' -exec sha256sum {} \; | sort)

echo ""
echo "=== Second adopt (apply — should be no-op) ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars" --apply

snapshot2=$(find "$target" -type f ! -path '*/.git/*' -exec sha256sum {} \; | sort)

if [ "$snapshot1" != "$snapshot2" ]; then
    echo "FAIL: second adopt modified the tree:"
    diff <(echo "$snapshot1") <(echo "$snapshot2") || true
    exit 1
fi
echo "  OK    Second adopt was a no-op (idempotent)"

echo ""
echo "✅ Idempotency test passed"
```

- [ ] **2. `tests/live/adopt-partial.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/PartialProject"
mkdir -p "$target"

# Seed with SOME of the artifacts — selene.toml + wally.toml present, everything else missing
cat > "$target/default.project.json" <<EOF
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
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/adopting-roblox-superpowers/scripts/adopt.luau "$target" "$vars" --apply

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
```

- [ ] **3. Make executable and run**

```bash
chmod +x tests/live/adopt-idempotent.sh tests/live/adopt-partial.sh
bash tests/live/adopt-idempotent.sh
bash tests/live/adopt-partial.sh
```

Expected: both exit 0 with ✅.

## Verification

Both tests pass. Critical invariants proven:
- Existing user files are never overwritten.
- Second run with no changes produces zero diff (idempotent).
- Partial adoption fills in only what's missing.

## Commit

```bash
git add tests/live/adopt-idempotent.sh tests/live/adopt-partial.sh
git commit -m "test: add adoption idempotency and partial-adoption live tests"
```
