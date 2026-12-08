---
type: Module
classes:
  - homeManager
name: modules/home/dotenvx.nix
run: nix run .#dotenvx
status: removed 2026-12-08
CONFIGURES:
  - "[[Tool/dotenvx]]"
USES:
  - "[[Package/dotenvx]]"
---

dotenvx CLI (and dx) in core. Uses pkgs/dotenvx.
