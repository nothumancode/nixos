---
type: Module
classes:
  - homeManager
feature: secrets
name: modules/home/secrets.nix
status: committed
CONFIGURES:
  - "[[Tool/age]]"
  - "[[Tool/fnox]]"
---

Machine secrets: links ~/.config/fnox/config.toml to the writable ~/nixos/fnox.toml, plus age.
