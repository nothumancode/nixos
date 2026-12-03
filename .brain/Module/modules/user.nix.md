---
type: Module
classes:
  - nixos
  - darwin
feature: user
name: modules/user.nix
status: committed
CONFIGURES:
  - "[[Tool/home-manager]]"
---

The user on NixOS hosts and Macs, with homeManager.machine applied through Home Manager (useGlobalPkgs). home-manager.backupFileExtension = "hm-backup".
