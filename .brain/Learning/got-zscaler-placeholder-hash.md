---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-zscaler-placeholder-hash
status: current
title: Behind Zscaler, a fetcher build with a placeholder hash fails TLS
ABOUT:
  - "[[Package/fnox]]"
  - "[[Package/mcpfs]]"
  - "[[Package/relate]]"
  - "[[Tool/zscaler]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/tls]]"
---

A fetchurl/fetchFromGitHub build with lib.fakeHash (or nix-update) fails TLS: nixpkgs then trusts only its own CA bundle. Hash sources from the client instead (`nix flake prefetch`, `nix store prefetch-file`), as pkgs/*/update.sh do.
