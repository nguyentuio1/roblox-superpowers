# Task 021: Library template — `.github/` (CI matrix + publish-on-tag)

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 020
**Blocks:** 024, 026

## Goal

GitHub Actions for a Luau library: CI matrix testing against multiple Luau versions, Wally publish on tag, and all the team-grade artifacts.

## Files

- Create: `templates/library/.github/workflows/ci.yml`
- Create: `templates/library/.github/workflows/publish.yml`
- Create: `templates/library/.github/CODEOWNERS`
- Create: `templates/library/.github/pull_request_template.md`
- Create: `templates/library/.github/ISSUE_TEMPLATE/bug.md`
- Create: `templates/library/.github/ISSUE_TEMPLATE/feature.md`
- Create: `templates/library/.github/ISSUE_TEMPLATE/security.md`
- Create: `templates/library/.github/dependabot.yml`

## Steps

- [ ] **1. `templates/library/.github/workflows/ci.yml`** — matrix over tool versions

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
    strategy:
      matrix:
        luau: ["0.632", "latest"]
    steps:
      - uses: actions/checkout@v4
      - name: Install Rokit
        uses: CompeyDev/setup-rokit@v0.1.2
      - name: Install tools
        run: rokit install
      - name: Wally install
        run: wally install
      - name: Selene
        run: selene src
      - name: StyLua check
        run: stylua --check src
      - name: gitleaks
        uses: gitleaks/gitleaks-action@v2
      - name: Lune tests
        run: lune run tests/run-all.luau
      - name: Strict-Luau scan
        run: |
          missing=$(find src -name '*.luau' -exec sh -c 'head -n1 "$1" | grep -q "^--!strict" || echo "$1"' _ {} \;)
          if [ -n "$missing" ]; then
            echo "::error::Files missing --!strict:"; echo "$missing"; exit 1
          fi
```

- [ ] **2. `templates/library/.github/workflows/publish.yml`** — Wally publish on tag

```yaml
name: publish

on:
  push:
    tags: ['v*']

permissions:
  contents: write

jobs:
  publish:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install Rokit
        uses: CompeyDev/setup-rokit@v0.1.2
      - name: Install tools
        run: rokit install
      - name: Wally login
        env:
          WALLY_TOKEN: ${{ secrets.WALLY_TOKEN }}
        run: echo "$WALLY_TOKEN" | wally login --stdin
      - name: Wally publish
        run: wally publish
      - name: Extract release notes
        id: notes
        run: |
          tag="${GITHUB_REF_NAME}"
          notes=$(awk "/## \[${tag#v}\]/,/## \[/" CHANGELOG.md | sed '$d')
          { echo "notes<<EOF"; echo "$notes"; echo "EOF"; } >> "$GITHUB_OUTPUT"
      - name: Create GitHub release
        uses: softprops/action-gh-release@v2
        with:
          body: ${{ steps.notes.outputs.notes }}
```

- [ ] **3. `templates/library/.github/CODEOWNERS`**

```
*               @{{GITHUB_ORG}}/maintainers
/src/           @{{GITHUB_ORG}}/maintainers
/tests/         @{{GITHUB_ORG}}/maintainers
/.github/       @{{GITHUB_ORG}}/devops
wally.toml      @{{GITHUB_ORG}}/maintainers
SECURITY.md     @{{GITHUB_ORG}}/security
```

- [ ] **4. `templates/library/.github/pull_request_template.md`**

```markdown
## Summary

## Type
- [ ] feat  - [ ] fix  - [ ] chore  - [ ] docs  - [ ] test  - [ ] refactor

## Tier classification
- [ ] Tier 1 — pure logic
- [ ] Tier 2 — service-dependent (document how the test runs)
- [ ] Tier 3 — visual (libraries rarely; flag reviewer if checked)

## Checklist
- [ ] Tests added/updated
- [ ] `--!strict` on new modules
- [ ] Public API documented in README
- [ ] CHANGELOG updated under `[Unreleased]`
- [ ] No breaking changes, OR: bumped major version + migration note in CHANGELOG
```

- [ ] **5. Issue templates**

`templates/library/.github/ISSUE_TEMPLATE/bug.md`:

```markdown
---
name: Bug report
about: Report a defect
labels: bug
---

## Describe the bug

## Minimal reproducible example
```lua
-- paste smallest code that reproduces
```

## Expected / Actual behavior

## Environment
- Library version:
- Luau version:
- Roblox version (if applicable):
```

`templates/library/.github/ISSUE_TEMPLATE/feature.md`:

```markdown
---
name: Feature request
about: Suggest a library improvement
labels: enhancement
---

## Use-case

## Proposed API
```lua
-- example calling code
```

## Alternatives considered
```

`templates/library/.github/ISSUE_TEMPLATE/security.md`:

```markdown
---
name: Security report (DO NOT USE — email instead)
about: Redirect
labels: security
---

**Do not file security issues publicly.** See [SECURITY.md](../SECURITY.md).
```

- [ ] **6. `templates/library/.github/dependabot.yml`**

```yaml
version: 2
updates:
  - package-ecosystem: github-actions
    directory: "/"
    schedule:
      interval: weekly
```

- [ ] **7. Validate YAML**

```bash
python -c "
import yaml
for f in ['templates/library/.github/workflows/ci.yml','templates/library/.github/workflows/publish.yml','templates/library/.github/dependabot.yml']:
    with open(f) as fh: yaml.safe_load(fh)
    print(f, 'OK')
" 2>/dev/null || node -e "
const yaml=require('js-yaml'); const fs=require('fs');
['templates/library/.github/workflows/ci.yml','templates/library/.github/workflows/publish.yml','templates/library/.github/dependabot.yml'].forEach(f=>{yaml.load(fs.readFileSync(f,'utf8'));console.log(f,'OK')});
"
```

## Verification

All 8 files exist, YAML parses.

## Commit

```bash
git add templates/library/.github/
git commit -m "feat(templates): add library template .github (CI matrix + wally publish on tag)"
```
