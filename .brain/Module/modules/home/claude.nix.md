---
type: Module
classes:
  - homeManager
name: modules/home/claude.nix
run: nix run .#claude
status: removed 2026-12-09
CONFIGURES:
  - "[[Tool/claude-code]]"
NEEDS_SECRET:
  - "[[Secret/ANTHROPIC_API_KEY]]"
  - "[[Secret/CLAUDE_CODE_OAUTH_TOKEN]]"
---

Claude Code with settings, plugins (claude-mods marketplace) and MCP servers. Package keeps its state in ~/.local/state/nix-run/claude.
