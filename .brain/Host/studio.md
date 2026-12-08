---
type: Host
name: studio
output: darwinConfigurations.studio
path: modules/darwin.nix
platform: nix-darwin
rebuild: nh darwin switch
status: evaluates; never built or switched
system: aarch64-darwin
title: Mac Studio
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/nix-darwin]]"
USES_PROFILE:
  - "[[Profile/darwin.base]]"
---

Mac Studio via nix-darwin, user rodat (/Users/rodat), zsh login shell, not behind Zscaler, official Nix installer (not Determinate). Listed by name in flake.nix; it has no file of its own.
