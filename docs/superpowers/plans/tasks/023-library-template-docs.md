# Task 023: Library template — docs + root files

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 020
**Blocks:** 024, 026

## Goal

Finish the library template with docs (README with API skeleton, CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT, LICENSE placeholder, branch protection guide).

## Files

- Create: `templates/library/README.md`
- Create: `templates/library/CHANGELOG.md`
- Create: `templates/library/CONTRIBUTING.md`
- Create: `templates/library/SECURITY.md`
- Create: `templates/library/CODE_OF_CONDUCT.md`
- Create: `templates/library/LICENSE.template`
- Create: `templates/library/docs/branch-protection.md`

## Steps

- [ ] **1. `templates/library/README.md`** — with API skeleton

```markdown
# {{PROJECT_NAME}}

{{PROJECT_DESCRIPTION}}

Scaffolded with [roblox-superpowers](https://github.com/<user>/roblox-superpowers).

## Installation (Wally)

```toml
[dependencies]
{{PROJECT_NAME}} = "{{WALLY_SCOPE}}/{{PROJECT_NAME}}@^0.1.0"
```

Then:

```bash
wally install
```

## Usage

```lua
local {{PROJECT_NAME}} = require(ReplicatedStorage.Packages.{{PROJECT_NAME}})

local result = {{PROJECT_NAME}}.sum(2, 3)
print(result)  --> 5
```

## API reference

### `{{PROJECT_NAME}}.sum(a: number, b: number): number`

Returns `a + b`. Example placeholder — replace with your library's real API.

## Development

```bash
rokit install
wally install
lune run tests/run-all.luau
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

See [LICENSE](LICENSE).
```

- [ ] **2. `templates/library/CHANGELOG.md`**

```markdown
# Changelog

Follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Project scaffolded with roblox-superpowers.
- Example `sum()` function with tests.
```

- [ ] **3. `templates/library/CONTRIBUTING.md`**

```markdown
# Contributing to {{PROJECT_NAME}}

## Rules

1. **TDD** — failing test first, minimal code to pass, refactor.
2. **Strict Luau** — every module starts with `--!strict`.
3. **Public API changes = PR with reviewer sign-off** + CHANGELOG note.
4. **Breaking changes = major version bump** per semver.
5. **Conventional Commits**.

## Local setup

```bash
rokit install
wally install
lune run tests/run-all.luau
selene src
stylua --check src
```

## Publishing

Maintainers only. Tag `vX.Y.Z` on `main` — the `publish.yml` workflow takes care of Wally publish + GitHub release.
```

- [ ] **4. `templates/library/SECURITY.md`**

```markdown
# Security policy

## Reporting a vulnerability

Email: `security@{{CONTACT_DOMAIN}}`. Acknowledgement within 72 hours.

Do **not** open a public issue for security reports.

## Supported versions

Latest minor line only.
```

- [ ] **5. `templates/library/CODE_OF_CONDUCT.md`** — Contributor Covenant 2.1 verbatim.

- [ ] **6. `templates/library/LICENSE.template`**

```
<Choose a license at scaffold time. For libraries, MIT or Apache-2.0 are most common.
GPL/copyleft licenses are unusual for Roblox libraries and may limit adoption.>
```

- [ ] **7. `templates/library/docs/branch-protection.md`** — abbreviated version of the game template's guide:

```markdown
# Branch protection for `main`

Recommended on GitHub (Settings → Branches → `main`):

- [x] Require PR with 1+ approvals
- [x] Require review from Code Owners
- [x] Required status check: `ci / lint-and-test` (both matrix entries)
- [x] Require branches up to date
- [x] Require signed commits (recommended)
- [ ] Allow force pushes (leave unchecked)
- [ ] Allow deletions (leave unchecked)

For release-critical libraries also enable:
- Linear history required
- Restrict pushes to release bots
```

- [ ] **8. Verify**

```bash
ls templates/library/README.md templates/library/CHANGELOG.md templates/library/CONTRIBUTING.md templates/library/SECURITY.md templates/library/CODE_OF_CONDUCT.md templates/library/LICENSE.template templates/library/docs/branch-protection.md
```

## Verification

All seven docs exist.

## Commit

```bash
git add templates/library/README.md templates/library/CHANGELOG.md templates/library/CONTRIBUTING.md templates/library/SECURITY.md templates/library/CODE_OF_CONDUCT.md templates/library/LICENSE.template templates/library/docs/
git commit -m "feat(templates): add library template docs + branch-protection guide"
```
