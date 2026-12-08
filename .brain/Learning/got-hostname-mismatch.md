---
type: Learning
confirmed: 2026-12-08
kind: Gotcha
name: got-hostname-mismatch
status: current
title: The WSL hostname is nixos but the config is rodat
ABOUT:
  - "[[Host/rodat]]"
  - "[[Module/modules/common.nix]]"
RECORDED_IN:
  - "[[Document/claude-memory-etc]]"
TAGGED:
  - "[[Topic/workflow]]"
---

Without "#rodat" nh builds the config named after the hostname and fails. modules/common.nix therefore sets programs.nh.flake to ~/nixos#<configName> on every machine (NH_FLAKE=/home/rodat/nixos#rodat here), from the name flake.nix gives the configuration.
