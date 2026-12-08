---
type: Module
classes:
  - flake
name: modules/flake/systems.nix
status: removed 2026-12-08; now in flake.nix
CONFIGURES:
  - "[[Tool/flake-parts]]"
---

Flake systems: x86_64-linux and aarch64-darwin. A machine of another system (e.g. aarch64-linux) needs it added here. Also the formatter (nixfmt-tree).
