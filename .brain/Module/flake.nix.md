---
type: Module
classes:
  - flake
name: flake.nix
status: uncommitted (2026-12-08)
---

Inputs and every output, written out: the nixos and darwin helpers that build each machine (passing inputs as specialArgs and setting host.configName), homeConfigurations.sandbox, packages (packages.nix plus the sandbox image), checks generated from the configurations and packages, the formatter (nixfmt-tree), templates and homeManagerModules.mise.
