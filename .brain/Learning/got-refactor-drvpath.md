---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-refactor-drvpath
status: current
title: Proving a refactor changes nothing
ABOUT:
  - "[[Module/modules/flake/checks.nix]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/layout]]"
---

Compare each check's drvPath with main's. Moving definitions can reorder list options (system-path, home-manager-path) with the same contents; then build both and diff the trees; only fontconfig cache names (keyed by output path) may differ.
