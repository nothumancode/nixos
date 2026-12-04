---
type: Module
classes:
  - homeManager
feature: doppler
name: modules/home/doppler.nix
CONFIGURES:
  - "[[Tool/doppler]]"
---

Installs Doppler and dg on personal machines. Login is outside Nix. The short name sg resolved to /run/wrappers/bin/sg (the system group-switching command) ahead of Home Manager on WSL.
