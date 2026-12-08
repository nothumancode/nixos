---
type: Module
classes:
  - nixos
  - darwin
  - homeManager
name: modules/nix.nix
status: removed 2026-12-08; now in modules/nixos.nix
CONFIGURES:
  - "[[Tool/nix]]"
---

Nix settings (flakes etc.). NixOS/nix-darwin manage the daemon and /etc/nix/nix.conf; on other Linux Home Manager writes only the user nix.conf. nix-daemon memory caps live on NixOS.
