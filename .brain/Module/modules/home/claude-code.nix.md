---
type: Module
classes:
  - homeManager
name: modules/home/claude-code.nix
status: committed
CONFIGURES:
  - "[[Tool/claude-code]]"
---

Claude Code from llm-agents through Home Manager's programs.claude-code, with mutableSettings: activation merges declared settings into a writable ~/.claude/settings.json, and mcpServers become a plugin named hm. Imported by core.nix and atuin.nix.
