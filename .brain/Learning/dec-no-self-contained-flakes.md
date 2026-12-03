---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-no-self-contained-flakes
status: current
title: Per-program self-contained flakes were tried and reverted
ABOUT:
  - "[[Module/modules/flake/home-packages.nix]]"
RECORDED_IN:
  - "[[Document/git-history]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/packaging]]"
---

Converting pi (then tmux, neovim, codex) into separate flakes was reverted at the user's request (worse for Nix best practice and stability; commit 25d2855). nix run packages now come from the main flake via home-packages.nix.
