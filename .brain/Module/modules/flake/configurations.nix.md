---
type: Module
classes:
  - flake
name: modules/flake/configurations.nix
status: removed 2026-12-08; now in flake.nix
CONFIGURES:
  - "[[Tool/home-manager]]"
  - "[[Tool/nix-darwin]]"
---

Declares darwinConfigurations/homeConfigurations outputs so several files can add entries.
