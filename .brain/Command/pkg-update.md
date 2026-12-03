---
type: Command
command: pkgs/<name>/update.sh [version]
name: pkg-update
FOR:
  - "[[Package/fnox]]"
  - "[[Package/mcpfs]]"
  - "[[Package/relate]]"
---

Move a pkgs/ package to its latest (or given) upstream release, then rebuild.
