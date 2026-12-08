---
type: Module
classes:
  - homeManager
name: modules/home/mcpfs.nix
run: nix run .#mcpfs
status: removed 2026-12-08
CONFIGURES:
  - "[[Tool/mcpfs]]"
USES:
  - "[[Package/mcpfs]]"
---

mcpfs (openai/mcpfs): MCP servers as a read-only FUSE filesystem. Linux only. Isolated: in no profile yet.
