---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-nix-run-state
status: current
title: How the nix run packages keep state
ABOUT:
  - "[[Command/nix-run-pkgs]]"
  - "[[Module/modules/home/claude.nix]]"
  - "[[Module/modules/home/neovim/default.nix]]"
  - "[[Module/modules/home/pi.nix]]"
  - "[[Module/modules/home/tmux/default.nix]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/packaging]]"
---

claude and pi use ~/.local/state/nix-run/<name> (sign in again there); Neovim loads config from the store and skips ~/.config/nvim; tmux runs its own server (tmux -L nix-run) saving sessions in ~/.local/state/nix-run/tmux, and prefix r reloads the file it started from. The tmux package doesn't bundle git (that made it 405 MiB). nixd looks for ~/nixos at start and skips option completion without it.
