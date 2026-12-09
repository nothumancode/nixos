---
type: Learning
confirmed: 2026-12-09
kind: Convention
name: conv-nix-run-package
status: current
title: "nix run packages live in packages.nix: the pkgs/ programs only"
ABOUT:
  - "[[Command/nix-run-pkgs]]"
  - "[[Module/packages.nix]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/packaging]]"
---

packages.nix holds every `nix run .#<name>` package: the programs packaged in pkgs/ (relate). Building one must need no secret, because CI pushes them to a public cache as check package-<name>. The agents' packages with this config's settings (claude, codex, pi) went with those settings on 2026-12-09 (dec-minimal-home).
