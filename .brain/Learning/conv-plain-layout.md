---
type: Learning
confirmed: 2026-12-08
kind: Convention
name: conv-plain-layout
status: current
title: |-
  Plain layout: flake.nix lists everything, and a module only takes effect once something imports it
ABOUT:
  - "[[Document/agents-md]]"
  - "[[Module/flake.nix]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/machine.nix]]"
TAGGED:
  - "[[Topic/layout]]"
---

No flake-parts and no automatic import. flake.nix lists every machine and output. A NixOS host is modules/nixos.nix plus its file under hosts/ (add it under nixosConfigurations); a Mac is a name in the darwinConfigurations list and modules/darwin.nix. A Home Manager feature is one file in modules/home/, listed in the imports of core.nix (portable) or machine.nix. Modules take `inputs` as their only extra argument; a host's user and configuration name are the options host.user and host.configName (conv-explicit-dependencies). New files need `git add -N` before the flake sees them.
