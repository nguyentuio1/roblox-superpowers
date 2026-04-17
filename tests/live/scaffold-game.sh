#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
target="$temp/MyTestGame"

vars='{"PROJECT_NAME":"MyTestGame","WALLY_SCOPE":"myorg","AUTHOR":"Jane Doe","GITHUB_ORG":"myorg","CONTACT_DOMAIN":"example.com","PROJECT_DESCRIPTION":"Test","LICENSE":"MIT"}'

echo "=== Scaffolding game into $target ==="
ROBLOX_SUPERPOWERS_ROOT="$(pwd)" lune run skills/scaffolding-roblox-project/scripts/scaffold.luau game "$target" "$vars"

echo ""
echo "=== Verifying file tree ==="
for f in \
    default.project.json wally.toml selene.toml stylua.toml rokit.toml .luaurc .gitignore .gitattributes \
    README.md CHANGELOG.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md LICENSE \
    docs/branch-protection.md \
    .vscode/settings.json .vscode/extensions.json \
    .github/workflows/ci.yml .github/workflows/release.yml .github/CODEOWNERS \
    .github/pull_request_template.md .github/dependabot.yml \
    .github/ISSUE_TEMPLATE/bug.md .github/ISSUE_TEMPLATE/feature.md .github/ISSUE_TEMPLATE/security.md \
    src/client/init.client.luau src/server/init.server.luau \
    src/shared/init.luau src/shared/Signal.luau src/shared/Types.luau \
    tests/run-all.luau tests/jest.config.luau tests/shared/Signal.spec.luau \
    .roblox-superpowers/rule-pack-version; do
    if [ -f "$target/$f" ]; then
        echo "  OK    $f"
    else
        echo "  FAIL  $f missing"
        exit 1
    fi
done

# LICENSE.template should be gone
if [ -f "$target/LICENSE.template" ]; then
    echo "FAIL: LICENSE.template was not removed"
    exit 1
fi
echo "  OK    LICENSE.template removed"

echo ""
echo "=== Verifying placeholder substitution ==="
# Match only template placeholders of form {{CAPS_SNAKE}}, not GitHub Actions ${{ expr }} syntax.
if grep -rEq '\{\{[A-Z_]+\}\}' "$target" --exclude-dir=.git; then
    echo "FAIL: unresolved placeholders found:"
    grep -rEn '\{\{[A-Z_]+\}\}' "$target" --exclude-dir=.git
    exit 1
fi
echo "  OK    No {{PLACEHOLDER}} strings remain"

echo ""
echo "=== Verifying README contains project name ==="
grep -q "MyTestGame" "$target/README.md" || { echo "FAIL: README missing project name"; exit 1; }
echo "  OK    README references MyTestGame"

echo ""
echo "=== Verifying wally.toml has correct package name ==="
grep -q '^name = "myorg/MyTestGame"' "$target/wally.toml" || { echo "FAIL: wally.toml package name wrong"; exit 1; }
echo "  OK    wally.toml package name"

echo ""
echo "=== Verifying strict-Luau on all source files ==="
while read -r f; do
    head -n1 "$f" | grep -q '^--!strict' || { echo "FAIL: $f missing --!strict"; exit 1; }
done < <(find "$target/src" -name '*.luau')
echo "  OK    All src files --!strict"

# If lune is installed, run the scaffolded test suite
if command -v lune >/dev/null 2>&1; then
    echo ""
    echo "=== Running scaffolded Lune test suite ==="
    (cd "$target" && lune run tests/run-all.luau)
fi

echo ""
echo "✅ Scaffold-game smoke test passed"
