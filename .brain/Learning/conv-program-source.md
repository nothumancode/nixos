---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-program-source
status: current
title: Where a feature's program comes from (first match wins)
ABOUT:
  - "[[Module/modules/home/wit.nix]]"
  - "[[Package/fnox]]"
  - "[[Package/relate]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/packaging]]"
---

1) its flake's Home Manager module (add the input with inputs.nixpkgs.follows = "nixpkgs" unless it must pin its own; e.g. wit); 2) a package from its flake or nixpkgs; 3) otherwise, or when nixpkgs lags, upstream's release binary packaged in pkgs/<name>/ (fnox, relate).
