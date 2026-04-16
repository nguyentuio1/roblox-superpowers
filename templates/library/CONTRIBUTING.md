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
