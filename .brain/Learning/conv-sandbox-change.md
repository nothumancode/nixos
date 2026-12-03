---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-sandbox-change
status: current
title: Change sandboxes through core.nix or hosts/sandbox
ABOUT:
  - "[[Command/sandbox-test]]"
  - "[[Host/sandbox]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/sandbox]]"
---

Sandboxes never switch; they start from the image. Test locally with `nix build .#sandbox-image && ./result | docker load`.
