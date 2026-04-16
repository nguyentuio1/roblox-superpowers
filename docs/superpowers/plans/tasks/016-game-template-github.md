# Task 016: Game template — `.github/` (CI, PR template, CODEOWNERS)

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 015
**Blocks:** 024, 026

## Goal

Ship the CI workflow and team-grade GitHub artifacts that every scaffolded game gets: lint + test CI, tag-driven release workflow, CODEOWNERS, PR template, issue templates, dependabot.

## Files

- Create: `templates/game/.github/workflows/ci.yml`
- Create: `templates/game/.github/workflows/release.yml`
- Create: `templates/game/.github/CODEOWNERS`
- Create: `templates/game/.github/pull_request_template.md`
- Create: `templates/game/.github/ISSUE_TEMPLATE/bug.md`
- Create: `templates/game/.github/ISSUE_TEMPLATE/feature.md`
- Create: `templates/game/.github/ISSUE_TEMPLATE/security.md`
- Create: `templates/game/.github/dependabot.yml`

## Steps

- [ ] **1. `templates/game/.github/workflows/ci.yml`**

```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  lint-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rokit
        uses: CompeyDev/setup-rokit@v0.1.2

      - name: Install project tools
        run: rokit install

      - name: Install Wally deps
        run: wally install

      - name: Selene
        run: selene src tests

      - name: StyLua check
        run: stylua --check src tests

      - name: gitleaks
        uses: gitleaks/gitleaks-action@v2
        env:
          GITLEAKS_LICENSE: ${{ secrets.GITLEAKS_LICENSE }}
        continue-on-error: false

      - name: Lune tests
        run: lune run tests/run-all.luau

      - name: Strict Luau check
        run: |
          missing=$(find src -name '*.luau' -exec sh -c 'head -n1 "$1" | grep -q "^--!strict" || echo "$1"' _ {} \;)
          if [ -n "$missing" ]; then
            echo "::error::Files missing --!strict:"
            echo "$missing"
            exit 1
          fi
```

- [ ] **2. `templates/game/.github/workflows/release.yml`**

```yaml
name: release

on:
  push:
    tags: ['v*']

permissions:
  contents: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rokit
        uses: CompeyDev/setup-rokit@v0.1.2

      - name: Install tools
        run: rokit install

      - name: Build place file
        run: |
          wally install
          rojo build default.project.json -o build/game.rbxlx

      - name: Extract release notes
        id: notes
        run: |
          tag="${GITHUB_REF_NAME}"
          notes=$(awk "/## \[${tag#v}\]/,/## \[/" CHANGELOG.md | sed '$d')
          {
            echo "notes<<EOF"
            echo "$notes"
            echo "EOF"
          } >> "$GITHUB_OUTPUT"

      - name: Create GitHub release
        uses: softprops/action-gh-release@v2
        with:
          body: ${{ steps.notes.outputs.notes }}
          files: build/game.rbxlx
```

- [ ] **3. `templates/game/.github/CODEOWNERS`**

```
# Repository CODEOWNERS
# See https://docs.github.com/en/repositories/managing-your-repositories-settings-and-security/customizing-your-repository/about-code-owners

# Defaults
*                   @{{GITHUB_ORG}}/engineering

# Ownership by area
/src/server/        @{{GITHUB_ORG}}/backend
/src/client/        @{{GITHUB_ORG}}/frontend
/src/shared/        @{{GITHUB_ORG}}/engineering
/tests/             @{{GITHUB_ORG}}/qa @{{GITHUB_ORG}}/engineering
/.github/           @{{GITHUB_ORG}}/devops
/selene.toml        @{{GITHUB_ORG}}/security
/wally.toml         @{{GITHUB_ORG}}/tech-leads
SECURITY.md         @{{GITHUB_ORG}}/security
```

Scaffolding substitutes `{{GITHUB_ORG}}` with what the user provides.

- [ ] **4. `templates/game/.github/pull_request_template.md`**

```markdown
## Summary
<!-- What does this PR change and why? -->

## Type
- [ ] feat  - [ ] fix  - [ ] chore  - [ ] docs  - [ ] test  - [ ] refactor

## Tier classification (MANDATORY)
- [ ] Tier 1 — pure logic (Lune-testable)
- [ ] Tier 2 — service-dependent (Studio-via-MCP tested)
- [ ] Tier 3 — visual / 3D / physics / UI layout (**human playtest required**)

### Tier 3 verification
<!-- If any Tier 3 boxes are checked, paste the human verification note here. -->

## Checklist
- [ ] Tests added/updated (Jest-Lua) and passing
- [ ] Selene + StyLua clean
- [ ] `--!strict` on all new modules
- [ ] CHANGELOG updated under `[Unreleased]`
- [ ] No secrets introduced (gitleaks clean)
- [ ] CODEOWNERS auto-requested reviewers

## Checkpoint log (auto-generated)
<!-- roblox-commit-flow inserts the compliance artifact here. Leave placeholder for manual PRs. -->
```

- [ ] **5. Issue templates**

`templates/game/.github/ISSUE_TEMPLATE/bug.md`:

```markdown
---
name: Bug report
about: Report a defect
labels: bug
---

## Describe the bug

## Steps to reproduce
1.
2.
3.

## Expected behavior

## Actual behavior

## Environment
- Roblox Studio version:
- Rojo version:
- Tool versions (`rokit list`):
```

`templates/game/.github/ISSUE_TEMPLATE/feature.md`:

```markdown
---
name: Feature request
about: Suggest an idea
labels: enhancement
---

## Problem
<!-- What is the user problem? -->

## Proposed solution

## Alternatives considered

## Additional context
```

`templates/game/.github/ISSUE_TEMPLATE/security.md`:

```markdown
---
name: Security report (DO NOT USE — email instead)
about: Redirects to private disclosure
labels: security
---

**Do not file security issues publicly.** See [SECURITY.md](../SECURITY.md) for the private disclosure process.
```

- [ ] **6. `templates/game/.github/dependabot.yml`**

```yaml
version: 2
updates:
  - package-ecosystem: github-actions
    directory: "/"
    schedule:
      interval: weekly
```

- [ ] **7. Validate**

```bash
node -e "
const yaml = require('js-yaml');
const fs = require('fs');
['templates/game/.github/workflows/ci.yml', 'templates/game/.github/workflows/release.yml', 'templates/game/.github/dependabot.yml'].forEach(f => {
  yaml.load(fs.readFileSync(f,'utf8'));
  console.log(f, 'OK');
});
" 2>/dev/null || python -c "
import yaml
for f in ['templates/game/.github/workflows/ci.yml','templates/game/.github/workflows/release.yml','templates/game/.github/dependabot.yml']:
    with open(f) as fh: yaml.safe_load(fh)
    print(f, 'OK')
"
```

## Verification

All eight files exist; YAML parses.

## Commit

```bash
git add templates/game/.github/
git commit -m "feat(templates): add game template GitHub CI/release/CODEOWNERS/PR/issue files"
```
