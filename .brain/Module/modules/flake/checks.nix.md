---
type: Module
classes:
  - flake
name: modules/flake/checks.nix
status: removed 2026-12-08; now in flake.nix
---

Generates the flake checks from every configuration: nixos-<name>, darwin-<name>, home-<name>, plus package-<name>. CI builds them per system.
