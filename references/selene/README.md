# roblox-superpowers Selene rule pack

## What this pack flags

| Violation | Why it matters |
|---|---|
| `loadstring(...)` | Arbitrary code execution; primary Roblox exploit primitive |
| `require(dynamicId)` where `dynamicId` is not a constant | Backdoor vector — attacker-controlled modules |
| `LocalPlayer` on a server script | Security boundary violation |
| RemoteEvent `.OnServerEvent` handler without explicit type/value guards | Untrusted input |
| DataStore key string built via `..` from non-sanitized variables | Key-injection vector |
| `HttpService:GetAsync(url)` in a LocalScript | Potential exfiltration |

## How to use in your project

Scaffolding copies `selene.toml` into your project root:

```toml
std = "roblox+roblox-security-stdlib"
# ... rest of the rules from roblox-security.toml
```

And `roblox-security-stdlib.yml` into `.selene/` where Selene expects it.

## Versioning

Rule-pack semantic version is recorded in scaffolded projects' `.roblox-superpowers/rule-pack-version` file. Bumps are always PR-reviewed. Rule pack follows its own semver independent of plugin version.

Current version: `1.0.0`.

## Custom lints beyond Selene

Some checks are not expressible in Selene's lint grammar. They are implemented in `skills/roblox-security-check/scripts/rules/` as Luau-based AST walkers (Phase 3 work, task 035). Covered there:
- `require(dynamicId)` dynamic-argument detection
- Server-side `LocalPlayer` reference
- Unguarded RemoteEvent handlers
- DataStore key concatenation
- Client-side HttpService URLs
