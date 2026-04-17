#!/usr/bin/env bash
set -euo pipefail

# Exit silently if not a Roblox project
if [ ! -f "default.project.json" ] && [ ! -f "wally.toml" ]; then
    exit 0
fi

# Print the one-line notice
mcp_status="unknown"
if command -v curl >/dev/null 2>&1; then
    # robloxstudio-mcp default port; adjust if the user's config differs
    if curl -sf -o /dev/null --max-time 1 "http://127.0.0.1:44755/ping" 2>/dev/null; then
        mcp_status="connected"
    else
        mcp_status="disconnected"
    fi
fi

echo "Roblox project detected — use /roblox-feature or the roblox-feature-workflow skill. MCP: $mcp_status."
echo "Remember: classify tier (1 pure / 2 service / 3 visual). Tier 3 requires human playtest confirmation."

# Check superpowers install status
sp_status="missing"
if [ -d "$HOME/.claude/plugins/cache/claude-plugins-official/superpowers" ]; then
    sp_status="installed"
fi

echo "superpowers: $sp_status (install for full TDD/branch-finishing discipline)"
