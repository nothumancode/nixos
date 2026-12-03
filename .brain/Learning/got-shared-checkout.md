---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-shared-checkout
status: current
title: Several agents may edit and switch ~/nixos at once
ABOUT:
  - "[[Command/rebuild]]"
  - "[[Project/nixos]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/workflow]]"
---

Switch from the working tree (nh os switch ~/nixos#rodat), never a copy: a copy without another session's edits undoes what it deployed (happened 2026-12-03: fnox briefly removed). A rebuild also deploys others' uncommitted changes, so mention that.
