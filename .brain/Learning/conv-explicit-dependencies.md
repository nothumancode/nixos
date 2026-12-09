---
type: Learning
confirmed: 2026-12-09
kind: Convention
name: conv-explicit-dependencies
status: current
title: |-
  Dependencies between modules are explicit: options not extra arguments, and import what you configure
ABOUT:
  - "[[Document/agents-md]]"
  - "[[Module/flake.nix]]"
  - "[[Module/modules/common.nix]]"
  - "[[Module/packages.nix]]"
TAGGED:
  - "[[Topic/layout]]"
---

`inputs` is the only argument beyond the module system's own (specialArgs in flake.nix, extraSpecialArgs in modules/common.nix). A host's user and configuration name are the options host.user (default rodat; hosts/beelink sets tomas) and host.configName (flake.nix sets it from the attribute name), declared in modules/common.nix. A module that sets or reads another module's options imports that module, even when core.nix or machine.nix already does; the module system loads a path once. So hosts/sandbox/home.nix imports modules/home/micro, whose languageTools option it sets, beside core.nix. A host-specific need stays in the host.
