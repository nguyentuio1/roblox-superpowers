# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-04-17

### Added
- 10 skills: using-roblox-superpowers, scaffolding-roblox-project, adopting-roblox-superpowers, reading-roblox-state, luau-tdd, roblox-security-check, verifying-visual-tier, roblox-commit-flow, release-roblox-project, roblox-feature-workflow
- 4 slash commands: /roblox-feature, /roblox-scaffold, /roblox-adopt, /roblox-release
- 1 agent: luau-code-reviewer
- Game and library templates with strict Luau, CI, CODEOWNERS, SECURITY.md, branch-protection guide
- Custom Roblox Selene rule pack (loadstring, dynamic require, server LocalPlayer, unguarded RemoteEvent, DataStore key safety, client-side HttpService)
- Tiered testing model (Lune → Studio-via-MCP → human gate)
- Checkpoint artifact system; PR body built from all artifacts
- Pre-commit + pre-push hooks (lint, test, gitleaks)
- Cross-agent compatibility: Claude Code primary, Gemini via GEMINI.md, MiniMax via AGENTS.md
- MCP drift detection

### Security
- gitleaks pre-push as hard stop
- Roblox-specific AST security rules
- MCP read-only (Inspector edition) recommended for all engineers

### Documentation
- README, install guide, architecture guide
- Failure playbook
- Branch-protection configuration guide
