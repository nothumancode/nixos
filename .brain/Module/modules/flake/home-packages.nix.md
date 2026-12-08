---
type: Module
classes:
  - flake
name: modules/flake/home-packages.nix
status: removed 2026-12-08; now in packages.nix
CONFIGURES:
  - "[[Tool/home-manager]]"
---

Turns a Home Manager module into a `nix run` package: evaluates HM with just that module for a placeholder user and wraps the program with its home-files (homeFilesIn keeps the closure small). Lists which modules get no package and why.
