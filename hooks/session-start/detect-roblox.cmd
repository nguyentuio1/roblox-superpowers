@echo off
if not exist "default.project.json" if not exist "wally.toml" exit /b 0

set mcp_status=unknown
where curl >nul 2>&1 && (
    curl -sf -o NUL --max-time 1 "http://127.0.0.1:44755/ping" >nul 2>&1 && (
        set mcp_status=connected
    ) || (
        set mcp_status=disconnected
    )
)

echo Roblox project detected — use /roblox-feature or the roblox-feature-workflow skill. MCP: %mcp_status%.
echo Remember: classify tier (1 pure / 2 service / 3 visual). Tier 3 requires human playtest confirmation.
