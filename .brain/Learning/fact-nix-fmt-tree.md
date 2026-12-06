---
type: Learning
confirmed: 2026-12-05
kind: Fact
name: fact-nix-fmt-tree
status: current
title: |-
  `nix fmt` is nixfmt-tree: every .nix file git tracks, except templates/bun/bun.nix
ABOUT:
  - "[[Command/fmt]]"
  - "[[Module/modules/flake/systems.nix]]"
SUPERSEDES:
  - "[[Learning/got-nix-fmt]]"
TAGGED:
  - "[[Topic/workflow]]"
---

Since 2026-12-05 the formatter is pkgs.nixfmt-tree (treefmt running nixfmt), so `nix fmt` and `nix fmt .` both format the tree and neither waits for stdin. templates/bun/bun.nix is excluded because bun2nix regenerates it on every bun install, without the final newline nixfmt would add (modules/flake/systems.nix).
