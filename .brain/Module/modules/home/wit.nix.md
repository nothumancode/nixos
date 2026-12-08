---
type: Module
classes:
  - homeManager
name: modules/home/wit.nix
status: removed 2026-12-08; now in modules/home/core.nix
CONFIGURES:
  - "[[Tool/wit]]"
NEEDS_SECRET:
  - "[[Secret/GH_TOKEN]]"
---

wit (thehumanworks/wit) via its HM module: wit and wit-mcp; authenticates with the gh login or GH_TOKEN.
