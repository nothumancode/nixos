---
type: Module
classes:
  - homeManager
feature: wit
name: modules/home/wit.nix
status: committed
CONFIGURES:
  - "[[Tool/wit]]"
NEEDS_SECRET:
  - "[[Secret/GH_TOKEN]]"
---

wit (thehumanworks/wit) via its HM module: wit and wit-mcp; authenticates with the gh login or GH_TOKEN.
