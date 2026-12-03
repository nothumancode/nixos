---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-core-portable
status: current
title: homeManager.core stays portable
ABOUT:
  - "[[Profile/homeManager.core]]"
  - "[[Profile/homeManager.machine]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/sandbox]]"
---

Anything needing a secret, a login or a background service goes in homeManager.machine (modules/home/machine.nix), not core: core is what sandboxes get.
