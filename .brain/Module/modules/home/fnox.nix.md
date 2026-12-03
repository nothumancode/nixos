---
type: Module
classes:
  - homeManager
feature: fnox
name: modules/home/fnox.nix
run: nix run .#fnox
status: uncommitted (2026-12-03)
CONFIGURES:
  - "[[Tool/fnox]]"
NEEDS_SECRET:
  - "[[Secret/FNOX_AGE_KEY]]"
USES:
  - "[[Package/fnox]]"
---

fnox CLI and shell hook in core (machines and sandboxes). Uses pkgs/fnox. Tracing off by default.
