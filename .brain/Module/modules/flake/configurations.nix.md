---
type: Module
classes:
  - flake
feature: configurations
name: modules/flake/configurations.nix
status: committed
CONFIGURES:
  - "[[Tool/home-manager]]"
  - "[[Tool/nix-darwin]]"
---

Declares darwinConfigurations/homeConfigurations outputs so several files can add entries.
