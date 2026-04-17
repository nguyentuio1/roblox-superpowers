# Install guide

## 1. Prerequisite — Claude Code (or another supported CLI)

- [Claude Code](https://claude.com/claude-code) — primary target.
- Gemini CLI — supported via `GEMINI.md`.
- MiniMax / other CLIs — supported via `AGENTS.md` fallback.

## 2. Install plugins

```bash
# superpowers (recommended, for full TDD/review discipline)
claude plugin install github:obra/superpowers

# roblox-superpowers
claude plugin install github:<user>/roblox-superpowers
```

## 3. Install Roblox toolchain via Rokit

Rokit manages per-project toolchains.

**macOS / Linux:**
```bash
curl -L https://github.com/rojo-rbx/rokit/releases/latest/download/rokit-linux-x86_64.zip -o rokit.zip
unzip rokit.zip
./rokit self-install
```

**Windows:** download the Windows zip from the same Releases page and run `rokit self-install.exe`.

Verify:
```bash
rokit --version
```

Scaffolded projects pin their tool versions in `rokit.toml`; running `rokit install` in a project dir installs exactly those versions.

## 4. Install robloxstudio-mcp

Follow https://github.com/boshyxd/robloxstudio-mcp#installation.

Verify: open Roblox Studio; the robloxstudio-mcp plugin indicator should show "Connected".

### MCP edition choice

| Use case | Edition |
|---|---|
| Individual engineer | **Inspector** (read-only; 21 tools incl. playtest control) |
| Studio admin / maintainer | Standard (can write, but **must not edit scripts** — Rojo owns scripts) |
| CI | None |

## 5. Install gitleaks (optional but recommended)

```bash
# macOS
brew install gitleaks
# Linux
wget https://github.com/gitleaks/gitleaks/releases/latest/download/gitleaks_linux_x64.tar.gz
tar -xf gitleaks_linux_x64.tar.gz && sudo mv gitleaks /usr/local/bin/
# Windows — download from releases page
```

## 6. Verify

```bash
cd /tmp
mkdir verify-rs && cd verify-rs
claude /roblox-scaffold
# Follow prompts; at the end, run:
rokit install
wally install
lune run tests/run-all.luau
```

If all tests pass and Rojo serves into Studio cleanly, you're ready.
