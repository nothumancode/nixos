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

The user on NixOS hosts and Macs, with homeManager.machine applied through Home Manager (useGlobalPkgs). The user is a per-system option, `user` (default rodat), declared in nixos.base and darwin.base; a host sets it (hosts/beelink: tomas), and nh.nix and docker.nix read config.user from the system. home-manager.backupFileExtension = "hm-backup".
