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
