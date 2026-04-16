# {{PROJECT_NAME}}

Roblox game, scaffolded with [roblox-superpowers](https://github.com/<user>/roblox-superpowers).

## Requirements

- [Rokit](https://github.com/rojo-rbx/rokit) installed (manages the Roblox CLI toolchain)
- Roblox Studio with [robloxstudio-mcp](https://github.com/boshyxd/robloxstudio-mcp) plugin
- Git + GitHub account

## Setup

```bash
rokit install     # installs rojo, wally, lune, selene, stylua
wally install     # installs Luau deps into Packages/
rojo serve        # in one terminal — keeps Studio synced
```

Open `default.project.json` in Studio via the Rojo plugin.

## Development loop

```bash
# In one terminal — Rojo keeps Studio synced with src/
rojo serve

# In another — run tests as you code
lune run tests/run-all.luau
```

Or use the `/roblox-feature` slash command in Claude Code to drive the full TDD pipeline.

## Directory layout

```
src/
├── client/    → StarterPlayerScripts/Client
├── server/    → ServerScriptService/Server
└── shared/    → ReplicatedStorage/Shared
tests/
├── jest.config.luau
├── run-all.luau      # Lune entry point
└── **/*.spec.luau    # Jest-Lua tests
```

## Branch protection

See `docs/branch-protection.md` for the recommended GitHub branch-protection setup.

## License

See `LICENSE`.
