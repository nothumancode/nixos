---
type: Module
classes:
  - nixos
  - darwin
  - homeManager
name: modules/nh.nix
status: removed 2026-12-08; now in modules/common.nix
CONFIGURES:
  - "[[Tool/nh]]"
---

nh and the `rebuild` alias (nh os/darwin/home switch). nh builds as the user, sudo only to activate. Flake path from NH_FLAKE; hosts whose config name differs from the hostname set "#name".
