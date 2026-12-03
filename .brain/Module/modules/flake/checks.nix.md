---
type: Module
classes:
  - flake
feature: checks
name: modules/flake/checks.nix
status: committed
---

Generates the flake checks from every configuration: nixos-<name>, darwin-<name>, home-<name>, plus package-<name>. CI builds them per system.
