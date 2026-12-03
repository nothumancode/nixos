---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-ci-from-checks
status: current
title: CI takes its list from the flake checks; never hard-code configurations
ABOUT:
  - "[[Module/modules/flake/checks.nix]]"
  - "[[Workflow/build]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/ci]]"
---

checks are generated from nixosConfigurations, darwinConfigurations and homeConfigurations, so a new host or machine entry is built and cached without editing build.yml.
