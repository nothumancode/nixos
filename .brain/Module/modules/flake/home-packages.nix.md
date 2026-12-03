---
type: Module
classes:
  - flake
feature: home-packages
name: modules/flake/home-packages.nix
status: committed
CONFIGURES:
  - "[[Tool/home-manager]]"
---

Turns a Home Manager module into a `nix run` package: evaluates HM with just that module for a placeholder user and wraps the program with its home-files (homeFilesIn keeps the closure small). Lists which modules get no package and why.
