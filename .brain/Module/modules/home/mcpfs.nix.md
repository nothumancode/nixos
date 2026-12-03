---
type: Module
classes:
  - homeManager
feature: mcpfs
name: modules/home/mcpfs.nix
run: nix run .#mcpfs
status: uncommitted (2026-12-03)
CONFIGURES:
  - "[[Tool/mcpfs]]"
USES:
  - "[[Package/mcpfs]]"
---

mcpfs (openai/mcpfs): MCP servers as a read-only FUSE filesystem. Linux only. Isolated: in no profile yet.
