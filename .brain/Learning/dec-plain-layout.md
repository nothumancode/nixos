---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-plain-layout
status: current
title: |-
  Plain flake: NixOS and nix-darwin with Home Manager inside; no flake-parts, import-tree or standalone Home Manager
ABOUT:
  - "[[Host/linux]]"
  - "[[Module/flake.nix]]"
  - "[[Module/modules/common.nix]]"
  - "[[Module/modules/darwin.nix]]"
  - "[[Module/modules/nixos.nix]]"
  - "[[Profile/homeManager.standalone]]"
  - "[[Tool/flake-parts]]"
  - "[[Tool/import-tree]]"
SUPERSEDES:
  - "[[Learning/conv-dendritic]]"
  - "[[Learning/dec-dendritic]]"
  - "[[Learning/got-distro-caches]]"
TAGGED:
  - "[[Topic/layout]]"
---

The user's goal (2026-12-08): "simplify this nixos setup. Do not use dendritic nix unless it's valuable enough to warrant the complexity ... My preference (if the right directional move short and long term) is to move to NixOS / nix-darwin + home-manager". The agent judged the dendritic layout not worth it here: four machines and one user; nothing outside the repo imported its modules; and what it cost was every NixOS option merged into nixos.base from ten files, two more inputs, options declared just so files could add configurations, and a page of rules for agents. Now flake.nix lists every machine and output, modules/nixos.nix and modules/darwin.nix (both importing modules/common.nix) are the system side, and modules/home/core.nix and machine.nix import one plain Home Manager module per feature. Modules take inputs as an argument (specialArgs); later the same day configName and user became the options host.configName and host.user (conv-explicit-dependencies).

Standalone Home Manager for other Linux (hosts/linux, homeManager.standalone) went too: no machine used it. homeConfigurations.sandbox stays, only as what the sandbox image is built from. Checked with a snapshot of every configuration before and after (packages, linked files, session variables, aliases, user services, nix settings, nh's flake): the only differences were the removals in dec-tooling-cut. Done on the branch feat/simplification, uncommitted; the dendritic layout is commit 6a1d6d5 and earlier.
