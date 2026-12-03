---
type: Module
classes:
  - homeManager
feature: claude
name: modules/home/claude.nix
run: nix run .#claude
status: committed
CONFIGURES:
  - "[[Tool/claude-code]]"
NEEDS_SECRET:
  - "[[Secret/ANTHROPIC_API_KEY]]"
  - "[[Secret/CLAUDE_CODE_OAUTH_TOKEN]]"
---

Claude Code with settings, plugins (claude-mods marketplace) and MCP servers. Package keeps its state in ~/.local/state/nix-run/claude.
