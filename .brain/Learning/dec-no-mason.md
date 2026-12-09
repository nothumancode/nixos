---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-no-mason
status: superseded
title: Neovim plugins and tools come from nixpkgs; no lazy.nvim or Mason
ABOUT:
  - "[[Module/modules/home/neovim/default.nix]]"
TAGGED:
  - "[[Topic/editor]]"
  - "[[Topic/tls]]"
---

Their runtime downloads don't work on NixOS or through Zscaler. Tools are appended to nvim's PATH so a project's own versions (nix develop, direnv, node_modules) win.
