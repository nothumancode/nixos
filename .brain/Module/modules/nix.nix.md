---
type: Module
classes:
  - nixos
  - darwin
  - homeManager
feature: nix
name: modules/nix.nix
status: committed
CONFIGURES:
  - "[[Tool/nix]]"
---

Nix settings (flakes etc.). NixOS/nix-darwin manage the daemon and /etc/nix/nix.conf; on other Linux Home Manager writes only the user nix.conf. nix-daemon memory caps live on NixOS.
