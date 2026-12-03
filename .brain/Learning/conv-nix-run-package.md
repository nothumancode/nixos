---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-nix-run-package
status: current
title: When a feature also gets a `nix run .#<name>` package
ABOUT:
  - "[[Command/nix-run-pkgs]]"
  - "[[Module/modules/flake/home-packages.nix]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
  - "[[Document/home-packages-nix]]"
TAGGED:
  - "[[Topic/packaging]]"
---

Add perSystem.packages.<name> in the feature's own file when (a) its program is packaged in pkgs/, or (b) this repo's config is the point (settings, plugins, skills, MCP servers), the program can be pointed at that config by a flag or env var, and building needs no secret (CI pushes packages to a public cache). Shell setup and services get none. CI caches each as check package-<name>; mention it in README. When borderline, say which condition fails and ask.
