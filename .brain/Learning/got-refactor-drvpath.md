---
type: Learning
confirmed: 2026-12-08
kind: Gotcha
name: got-refactor-drvpath
status: current
title: Proving a refactor changes nothing
ABOUT:
  - "[[Module/flake.nix]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/layout]]"
---

Compare each check's drvPath with main's. Moving definitions can reorder list options (system-path, home-manager-path) with the same contents; then build both and diff the trees; only fontconfig cache names (keyed by output path) may differ. When the change also removes things, drvPaths can't match: evaluate a snapshot of each configuration before and after instead (home.packages names, home.file keys, session variables, aliases, user services, nix.settings, programs.nh.flake) and check that the diff is only what was meant, as the 2026-12-08 move to the plain layout did.
