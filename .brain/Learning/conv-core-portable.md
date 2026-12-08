---
type: Learning
confirmed: 2026-12-08
kind: Convention
name: conv-core-portable
status: current
title: modules/home/core.nix stays portable
ABOUT:
  - "[[Profile/homeManager.core]]"
  - "[[Profile/homeManager.machine]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/sandbox]]"
---

Anything needing a secret, a login or a background service goes in modules/home/machine.nix, not core.nix: core is what sandboxes get on its own.
