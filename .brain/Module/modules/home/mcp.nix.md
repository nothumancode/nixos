---
type: Module
classes:
  - homeManager
name: modules/home/mcp.nix
status: removed 2026-12-08; now in modules/home/claude.nix
CONFIGURES:
  - "[[Tool/radius]]"
NEEDS_SECRET:
  - "[[Secret/RADIUS_API_KEY]]"
---

Shared MCP servers (radius) for the agents.
