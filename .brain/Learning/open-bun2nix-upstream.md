---
type: Learning
confirmed: 2026-12-05
kind: Open
name: open-bun2nix-upstream
status: open
title: The bun template uses Mic92's bun2nix fork until nix-community's reads Bun 1.4 lockfiles
ABOUT:
  - "[[Module/modules/flake/templates.nix]]"
  - "[[Tool/bun2nix]]"
TAGGED:
  - "[[Topic/packaging]]"
---

nix-community/bun2nix 2.1.2 fails on Bun 1.4's bun.lock with "Unsupported lockfile version: '2'" (checked 2026-12-05); github:Mic92/bun2nix reads it, and numtide's llm-agents uses the same fork. When a nix-community release reads lockfile version 2, point templates/bun/flake.nix back at github:nix-community/bun2nix, regenerate bun.nix with it and test the template, then delete this item.
