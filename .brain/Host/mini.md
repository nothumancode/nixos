---
type: Host
name: mini
output: darwinConfigurations.mini
path: modules/darwin.nix
platform: nix-darwin
rebuild: nh darwin switch
status: evaluates; never built or switched
system: aarch64-darwin
title: Mac mini
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/nix-darwin]]"
USES_PROFILE:
  - "[[Profile/darwin.base]]"
---

Mac mini via nix-darwin; the same modules/darwin.nix as studio, apart from its name.
