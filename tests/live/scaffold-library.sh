#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/MyTestLib"

vars='{"PROJECT_NAME":"MyTestLib","WALLY_SCOPE":"myorg","AUTHOR":"Jane Doe","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"Utility library","LICENSE":"MIT"}'

echo "=== Scaffolding library into $target ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/scaffolding-roblox-project/scripts/scaffold.luau library "$target" "$vars"

echo ""
echo "=== Verifying file tree ==="
for f in \
    default.project.json wally.toml selene.toml stylua.toml rokit.toml .luaurc .gitignore .gitattributes \
    README.md CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE \
    docs/branch-protection.md \
    .github/workflows/ci.yml .github/workflows/publish.yml .github/CODEOWNERS \
    .github/pull_request_template.md .github/dependabot.yml \
    .github/ISSUE_TEMPLATE/bug.md .github/ISSUE_TEMPLATE/feature.md .github/ISSUE_TEMPLATE/security.md \
    src/init.luau \
    tests/run-all.luau tests/jest.config.luau tests/sum.spec.luau \
    .roblox-superpowers/rule-pack-version; do
    if [ -f "$target/$f" ]; then
        echo "  OK    $f"
    else
        echo "  FAIL  $f missing"
        exit 1
    fi
done

# Placeholders resolved — match only {{CAPS_SNAKE}}, not GitHub Actions ${{ expr }}.
if grep -rEq '\{\{[A-Z_]+\}\}' "$target" --exclude-dir=.git; then
    echo "FAIL: unresolved placeholders"
    grep -rEn '\{\{[A-Z_]+\}\}' "$target" --exclude-dir=.git
    exit 1
fi
echo "  OK    No placeholders remain"

# Wally package
grep -q '^name = "myorg/MyTestLib"' "$target/wally.toml" || { echo "FAIL: wally.toml package name"; exit 1; }
echo "  OK    wally.toml package name"

# Strict Luau
while read -r f; do
    head -n1 "$f" | grep -q '^--!strict' || { echo "FAIL: $f missing --!strict"; exit 1; }
done < <(find "$target/src" "$target/tests" -name '*.luau')
echo "  OK    All source files --!strict"

if command -v lune >/dev/null 2>&1; then
    echo ""
    echo "=== Running scaffolded Lune test suite ==="
    (cd "$target" && lune run tests/run-all.luau)
fi

echo ""
echo "✅ Scaffold-library smoke test passed"
