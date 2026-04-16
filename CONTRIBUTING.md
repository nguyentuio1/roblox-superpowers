# Contributing

Thanks for helping make `roblox-superpowers` better.

## Development rules

1. **TDD** — write a failing test first, then the minimal code to pass.
2. **Conventional Commits** — `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`.
3. **One PR per concern** — don't bundle unrelated changes.
4. **Update CHANGELOG** under `[Unreleased]`.
5. **Skill changes require skill-test coverage** — see `tests/README.md`.

## Running plugin self-tests

```bash
lune run tests/run-all.luau
```

## Pull request checklist

- [ ] Tests added/updated and passing
- [ ] Selene + StyLua clean
- [ ] CHANGELOG entry under `[Unreleased]`
- [ ] Skill changes: `SKILL.md` + `AGENTS.md` + `GEMINI.md` all updated
- [ ] Documentation updated if behavior changes
