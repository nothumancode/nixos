---
type: Learning
confirmed: 2026-12-03
kind: Preference
name: pref-commits
status: current
title: Don't commit or push unless asked; never clobber other agents' work
ABOUT:
  - "[[Project/nixos]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/git]]"
  - "[[Topic/workflow]]"
---

Several agents often work in ~/nixos at once. Commit only your own files (git add -p if hunks are mixed), never overwrite or revert another session's edits, and say what you left uncommitted.
