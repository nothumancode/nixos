---
type: Host
name: linux
output: homeConfigurations.rodat (+ "<user>@<hostname>" entries)
path: hosts/linux
platform: standalone Home Manager
rebuild: nh home switch
status: built and cached by CI (check home-rodat)
system: x86_64-linux
title: Other Linux
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/home-manager]]"
USES_PROFILE:
  - "[[Profile/homeManager.machine]]"
  - "[[Profile/homeManager.standalone]]"
---

Any Linux without NixOS (including another distro on WSL): homeManager.machine + homeManager.standalone. Per-machine entries for other usernames, architectures or zscaler.enable.
