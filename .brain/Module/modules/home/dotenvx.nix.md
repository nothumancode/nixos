---
type: Module
classes:
  - homeManager
feature: dotenvx
name: modules/home/dotenvx.nix
run: nix run .#dotenvx
status: uncommitted (2026-12-04)
CONFIGURES:
  - "[[Tool/dotenvx]]"
USES:
  - "[[Package/dotenvx]]"
---

dotenvx CLI (and dx) in core. Uses pkgs/dotenvx.
