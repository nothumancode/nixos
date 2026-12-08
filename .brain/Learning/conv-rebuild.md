---
type: Learning
confirmed: 2026-12-08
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

`rebuild` runs nh os switch (NixOS) or nh darwin switch (Macs). Flakes only see files git tracks, so `git add -N` new files before building. Switch from the working tree ~/nixos, never a copy.
