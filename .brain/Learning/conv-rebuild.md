---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-rebuild
status: current
title: Apply changes with rebuild; git add -N new files first
ABOUT:
  - "[[Command/git-add-n]]"
  - "[[Command/rebuild]]"
  - "[[Tool/nh]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/workflow]]"
---

`rebuild` runs nh os switch (NixOS), nh darwin switch (Macs) or nh home switch (other Linux). Flakes only see files git tracks, so `git add -N` new files before building. Switch from the working tree ~/nixos, never a copy.
