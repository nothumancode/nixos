---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-dendritic
status: superseded
title: "Dendritic layout: one feature per file, all files are flake-parts modules"
ABOUT:
  - "[[Profile/homeManager.core]]"
  - "[[Profile/homeManager.machine]]"
  - "[[Tool/flake-parts]]"
  - "[[Tool/import-tree]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/layout]]"
---

Every .nix under hosts/ and modules/ is a flake-parts module imported by import-tree. A new tool is one file setting flake.modules.<class>.<name> for each class it applies to (nixos, darwin, homeManager), not split by platform; never a plain imports = [ ./x.nix ], a separate home.nix, or a host edit for something not host-specific. Plain Nix files (data, hardware config) start with "_". Inner modules take inputs from the file's own { inputs, ... }:, never specialArgs. Every module is also a flake output. A new HM feature only takes effect once a profile (core or machine) lists it.
