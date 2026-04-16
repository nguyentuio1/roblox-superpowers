# Task 005: Plugin's own GitHub Actions CI

**Phase:** 1 — Foundation
**Status:** pending
**Depends on:** 001, 002
**Blocks:** 013

## Goal

Set up CI so PRs to this plugin are tested automatically. Runs skill self-tests, validates JSON manifests, lints markdown, and checks for broken relative links.

## Files

- Create: `.github/workflows/plugin-ci.yml`
- Create: `.github/pull_request_template.md`
- Create: `.github/dependabot.yml`

## Steps

- [ ] **1. Create `.github/workflows/plugin-ci.yml`**

```yaml
name: plugin-ci

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  validate-manifests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Validate JSON manifests
        run: |
          for f in package.json plugin.json hooks/hooks.json; do
            node -e "JSON.parse(require('fs').readFileSync('$f','utf8'))"
            echo "$f OK"
          done

  lint-markdown:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - name: Install markdownlint-cli2
        run: npm i -g markdownlint-cli2@0.14.0
      - name: Lint
        run: markdownlint-cli2 "**/*.md" "#node_modules"

  check-links:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: lycheeverse/lychee-action@v2
        with:
          args: --no-progress --exclude-mail --exclude 'example\.com' './**/*.md'
          fail: true

  self-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install Rokit
        run: |
          curl -L https://github.com/rojo-rbx/rokit/releases/latest/download/rokit-linux-x86_64.zip -o rokit.zip
          unzip rokit.zip
          ./rokit self-install
          echo "$HOME/.rokit/bin" >> $GITHUB_PATH
      - name: Install tools
        run: rokit install || true
      - name: Run plugin self-tests
        run: |
          if [ -f tests/run-all.luau ] && command -v lune >/dev/null; then
            lune run tests/run-all.luau
          else
            echo "Self-tests not yet set up (task 006 pending). Skipping."
          fi
```

- [ ] **2. Create `.github/pull_request_template.md`**

```markdown
## Summary
<!-- What does this PR change and why? -->

## Type of change
- [ ] feat (new feature)
- [ ] fix (bug fix)
- [ ] chore (tooling / maintenance)
- [ ] docs (documentation)
- [ ] test (test-only change)
- [ ] refactor (code reorganization without behavior change)

## Checklist
- [ ] Tests added/updated and passing
- [ ] CHANGELOG updated under `[Unreleased]`
- [ ] Skill changes touch `SKILL.md` + `AGENTS.md` + `GEMINI.md` together
- [ ] Conventional Commit message used
- [ ] No secrets introduced
```

- [ ] **3. Create `.github/dependabot.yml`**

```yaml
version: 2
updates:
  - package-ecosystem: github-actions
    directory: "/"
    schedule:
      interval: weekly
  - package-ecosystem: npm
    directory: "/"
    schedule:
      interval: weekly
```

- [ ] **4. Validate YAML syntax locally**

```bash
# Using Python PyYAML if available, otherwise node
node -e "
const yaml = require('js-yaml');
const fs = require('fs');
['.github/workflows/plugin-ci.yml', '.github/dependabot.yml'].forEach(f => {
  yaml.load(fs.readFileSync(f,'utf8'));
  console.log(f, 'OK');
});
" 2>/dev/null || python -c "
import yaml
for f in ['.github/workflows/plugin-ci.yml', '.github/dependabot.yml']:
    with open(f) as fh: yaml.safe_load(fh)
    print(f, 'OK')
"
```

Expected: two `OK` lines.

## Verification

All three files exist and parse cleanly. Actual CI run will be verified after first push to GitHub (in task 013 smoke test).

## Commit

```bash
git add .github/workflows/plugin-ci.yml .github/pull_request_template.md .github/dependabot.yml
git commit -m "ci: add plugin self-test workflow and PR templates"
```
