---
type: Learning
confirmed: 2026-12-08
kind: Convention
name: conv-single-cache-list
status: current
title: modules/caches.nix is the only list of binary caches
ABOUT:
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
  - "[[Module/modules/caches.nix]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/caching]]"
---

Add or change caches only there; modules/common.nix applies it, and the sandbox image, CI and the doctor read it too. Never run `cachix use`.
