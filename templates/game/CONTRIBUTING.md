# Contributing

## Development rules (enforced by CI and pre-commit)

1. **TDD** — failing test first, minimal code to pass, refactor.
2. **Tier-classify every change** — Tier 1 (pure) / Tier 2 (service) / Tier 3 (visual). Tier 3 requires human playtest confirmation recorded in the PR body.
3. **Strict Luau** — every new module begins with `--!strict`.
4. **Conventional Commits** — `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`, `perf:`, `ci:`, `build:`, `style:`, `revert:`.
5. **Never `--no-verify` git hooks** without team approval.
6. **No secrets in commits** — gitleaks runs pre-push; a hit is a hard stop.

## Running locally

```bash
rokit install
wally install
lune run tests/run-all.luau
selene src tests
stylua --check src tests
```

## Pull requests

Use the template — don't delete sections. Fill in the tier checklist honestly.
