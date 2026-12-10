---
type: Module
classes:
  - homeManager
name: modules/home/atuin.nix
status: committed
CONFIGURES:
  - "[[Tool/atuin]]"
  - "[[Tool/pi]]"
---

atuin with bash and zsh integration on every machine (not sandboxes): enter_accept on, update checks off, both shells in search, the daemon as a Home Manager service (systemd socket on Linux, launchd on macOS) with daemon-fuzzy search and thread capture; Claude Code's Bash hooks and atuin MCP server through claude-code.nix; pi's atuin extension and an extension registering the MCP server.
