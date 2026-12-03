---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-sudo-nixos-rebuild
status: current
title: sudo nixos-rebuild fails on the user-owned checkout
ABOUT:
  - "[[Command/rebuild]]"
  - "[[Tool/nh]]"
RECORDED_IN:
  - "[[Document/claude-memory-etc]]"
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/workflow]]"
---

Nix refuses a git repo owned by another user ("not owned by current user"). nh builds as the user and uses sudo only to activate; nixos-rebuild --sudo works too.
