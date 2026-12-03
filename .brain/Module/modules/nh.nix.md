---
type: Module
classes:
  - nixos
  - darwin
  - homeManager
feature: nh
name: modules/nh.nix
status: committed
CONFIGURES:
  - "[[Tool/nh]]"
---

nh and the `rebuild` alias (nh os/darwin/home switch). nh builds as the user, sudo only to activate. Flake path from NH_FLAKE; hosts whose config name differs from the hostname set "#name".
