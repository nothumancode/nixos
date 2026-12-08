---
type: Learning
confirmed: 2026-12-08
kind: Convention
name: conv-ci-from-checks
status: current
title: CI takes its list from the flake checks; never hard-code configurations
ABOUT:
  - "[[Module/flake.nix]]"
  - "[[Workflow/build]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/ci]]"
---

flake.nix generates checks from nixosConfigurations, darwinConfigurations, homeConfigurations and packages, so a new host or package is built and cached without editing build.yml.
