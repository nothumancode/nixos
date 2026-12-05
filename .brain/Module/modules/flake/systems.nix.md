---
type: Module
classes:
  - flake
feature: systems
name: modules/flake/systems.nix
status: committed
CONFIGURES:
  - "[[Tool/flake-parts]]"
---

Flake systems: x86_64-linux and aarch64-darwin. A machine of another system (e.g. aarch64-linux) needs it added here. Also the formatter (nixfmt-tree).
