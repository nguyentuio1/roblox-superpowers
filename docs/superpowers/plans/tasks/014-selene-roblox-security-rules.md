# Task 014: Custom Selene Roblox security rule pack

**Phase:** 2 — Scaffolding & Adoption
**Status:** pending
**Depends on:** 009
**Blocks:** 015, 020, 032, 033, 035, 044

## Goal

Ship a custom Selene config + standard library additions that flag Roblox-specific security dangers:
- `loadstring` usage
- `require(assetId)` with dynamic IDs
- `LocalPlayer` accessed on server
- Unvalidated RemoteEvent/RemoteFunction args
- DataStore keys built from user input
- HTTP URLs hardcoded in scripts bound to clients

## Files

- Create: `references/selene/roblox-security.toml`
- Create: `references/selene/roblox-security-stdlib.toml`
- Create: `references/selene/README.md`

## Steps

- [ ] **1. Create `references/selene/roblox-security.toml`** (the user-facing config projects consume)

```toml
# roblox-superpowers — Selene config for Roblox security
std = "roblox+roblox-security-stdlib"

[config]
# Forbid loadstring entirely — it's the #1 exploit primitive
unused_variable = "deny"
global_usage = "deny"

[lints]
# Critical: loadstring allows arbitrary code execution if inputs are attacker-controlled
deprecated = "deny"
almost_swapped = "deny"
bad_string_escape = "deny"
divide_by_zero = "deny"
empty_if = "warn"
empty_loop = "warn"
high_cyclomatic_complexity = { threshold = 15 }
incorrect_standard_library_use = "deny"
mismatched_arg_count = "deny"
multiple_statements = "deny"
must_use = "deny"
parenthese_conditions = "warn"
shadowing = "deny"
suspicious_reverse_loop = "deny"
type_check_inside_call = "deny"
undefined_variable = "deny"
unscoped_variables = "deny"
unused_variable = "deny"
```

- [ ] **2. Create `references/selene/roblox-security-stdlib.toml`** (a stdlib extension marking dangerous APIs)

```toml
# Extends the built-in Roblox stdlib with deny-rules for dangerous primitives.
# Apply alongside std = "roblox+roblox-security-stdlib".

[selene]
base = "roblox"

# Deny: arbitrary code execution
[globals."loadstring"]
args = []
# Marked removed → Selene will flag any use.
removed = true

# Deny: dynamic model injection (asset-ID backdoor vector)
# We cannot statically enforce "constant only" via stdlib, so we wrap `require`
# in a companion lint. Scaffolding adds a custom lint file below.
```

- [ ] **3. Create `references/selene/README.md`**

```markdown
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
```

- [ ] **4. Verify TOML syntax**

```bash
python -c "
import tomllib
for f in ['references/selene/roblox-security.toml', 'references/selene/roblox-security-stdlib.toml']:
    with open(f,'rb') as fh: tomllib.load(fh)
    print(f, 'OK')
" 2>/dev/null || node -e "
const toml = require('toml');
const fs = require('fs');
['references/selene/roblox-security.toml','references/selene/roblox-security-stdlib.toml'].forEach(f => {
    toml.parse(fs.readFileSync(f,'utf8'));
    console.log(f, 'OK');
});
"
```

Expected: two `OK` lines.

- [ ] **5. Version stamp**

```bash
echo "1.0.0" > references/selene/VERSION
```

## Verification

- Three config files plus README + VERSION exist.
- Both TOML files parse.
- README enumerates all intended checks and clearly labels AST-walker work as Phase 3.

## Commit

```bash
git add references/selene/
git commit -m "feat(security): add Roblox Selene rule pack v1.0.0"
```
