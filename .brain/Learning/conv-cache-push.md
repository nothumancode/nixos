---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-cache-push
status: superseded
title: Run cache-push after every successful rebuild
ABOUT:
  - "[[Cache/nixos-rodat.cachix.org]]"
  - "[[Command/cache-push]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/caching]]"
  - "[[Topic/workflow]]"
---

Part of finishing a change. Uploads to nixos-rodat.cachix.org, skipping what it or cache.nixos.org already has; needs no sudo. CI also pushes every configuration on pushes to main and PRs.
