# Security policy

## Reporting a vulnerability

Email: `security@{{CONTACT_DOMAIN}}`. Acknowledgement within 72 hours.

Do **not** open a public issue for security reports.

## MCP permission roles

| Role | MCP Edition | Notes |
|---|---|---|
| All engineers | Inspector (read-only) | 21 read tools incl. playtest |
| Tech leads / maintainers | Standard | Must never edit scripts via MCP |
| CI | None | CI runs Lune only |

Violations of the "Rojo owns scripts" rule create drift between git and Studio and **must be treated as incidents**.
