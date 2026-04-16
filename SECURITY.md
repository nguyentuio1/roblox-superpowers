# Security policy

## Supported versions

| Version | Supported |
|---|---|
| Latest minor | ✅ |
| Older | ❌ |

## Reporting a vulnerability

Email: security@<user>.example (replace before publishing).

Do **not** open a public issue for security reports. You will receive acknowledgement within 72 hours.

## MCP permission model for adopters

`roblox-superpowers` uses [robloxstudio-mcp](https://github.com/boshyxd/robloxstudio-mcp). Studio admins should provision per-role:

| Role | MCP Edition | Notes |
|---|---|---|
| All engineers | **Inspector (read-only)** | 21 read tools incl. playtest control. Safe default. |
| Tech leads / maintainers | Standard | **Still must NOT edit scripts via MCP** — Rojo owns scripts. |
| CI | None | CI runs Lune only; never connects to Studio. |

Violations of the "Rojo owns scripts" rule create git/Studio drift and MUST be treated as incidents.
