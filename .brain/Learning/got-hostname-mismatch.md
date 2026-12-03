---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-hostname-mismatch
status: current
title: The WSL hostname is nixos but the config is rodat
ABOUT:
  - "[[Host/rodat]]"
  - "[[Module/modules/nh.nix]]"
RECORDED_IN:
  - "[[Document/claude-memory-etc]]"
TAGGED:
  - "[[Topic/workflow]]"
---

Without "#rodat" nh builds the config named after the hostname and fails; NH_FLAKE=/home/rodat/nixos#rodat. Macs set programs.nh.flake with their name too.
