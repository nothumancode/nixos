---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-build-limits
status: current
title: Nix build limits on the WSL VM after a freeze
ABOUT:
  - "[[Command/rebuild]]"
  - "[[Host/rodat]]"
  - "[[Module/modules/nixos.nix]]"
RECORDED_IN:
  - "[[Document/git-history]]"
TAGGED:
  - "[[Topic/performance]]"
---

A from-source fnox build froze the machine (Nix defaults: 16 builds x 16 cores on 16 threads/11 GiB). hosts/wsl.nix sets max-jobs = 4, cores = 4; nix-daemon is throttled at 60% RAM, killed at 75%, with lower CPU priority (modules/nixos.nix). One-off: rebuild -j 2 --cores 8. The Macs keep Nix defaults.
