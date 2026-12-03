---
type: Module
classes:
  - homeManager
feature: mcp
name: modules/home/mcp.nix
status: committed
CONFIGURES:
  - "[[Tool/radius]]"
NEEDS_SECRET:
  - "[[Secret/RADIUS_API_KEY]]"
---

Shared MCP servers (radius) for the agents.
