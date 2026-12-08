---
type: Module
classes:
  - homeManager
name: modules/home/secrets.nix
status: removed 2026-12-08; now in modules/home/machine.nix
CONFIGURES:
  - "[[Tool/age]]"
  - "[[Tool/fnox]]"
---

Machine secrets: links ~/.config/fnox/config.toml to the writable ~/nixos/fnox.toml, plus age.
