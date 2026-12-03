---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-all-platforms
status: current
title: Check every platform evaluates; format; guard platform code
ABOUT:
  - "[[Command/flake-check]]"
  - "[[Command/fmt]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/macos]]"
---

One config for x86_64-linux and aarch64-darwin: run `nix flake check --no-build --all-systems` (works from any machine) and `nix fmt .`. Guard with pkgs.stdenv.hostPlatform.isDarwin / isLinux ($OSTYPE in scripts). `pkgs.stdenv.hostPlatform == "darwin"` is valid Nix but always false (it is an attrset).
