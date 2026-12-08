---
type: Host
name: linux
output: homeConfigurations.rodat (+ "<user>@<hostname>" entries)
path: ""
platform: standalone Home Manager
rebuild: nh home switch
status: removed 2026-12-08
system: x86_64-linux
title: Other Linux
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/home-manager]]"
---

Was standalone Home Manager for any Linux without NixOS (homeConfigurations.rodat). Removed on 2026-12-08: no machine used it, and the config is now NixOS or nix-darwin with Home Manager inside.
