---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-config-location
status: current
title: Config lives in ~/nixos, user-owned; no /etc/nixos symlink
ABOUT:
  - "[[Host/rodat]]"
  - "[[Project/nixos]]"
RECORDED_IN:
  - "[[Document/claude-memory-etc]]"
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/layout]]"
---

So edits need no sudo. /etc/nixos.bak is the copy from before the move. The explicit path was chosen over a symlink.
