---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-git-init-identity
status: current
title: A fresh git init commits with the default host's identity
ABOUT:
  - "[[Module/modules/home/gh.nix]]"
  - "[[Tool/git]]"
TAGGED:
  - "[[Topic/git]]"
---

Identity comes from the remote URL; until a GHE remote is added, work repos commit as personal. Fix with git commit --amend --reset-author. New GitHub hosts go in accounts in gh.nix.
