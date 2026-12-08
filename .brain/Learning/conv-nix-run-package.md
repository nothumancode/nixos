---
type: Learning
confirmed: 2026-12-08
kind: Convention
name: conv-nix-run-package
status: current
title: "nix run packages live in packages.nix: the agents and the pkgs/ programs only"
ABOUT:
  - "[[Command/nix-run-pkgs]]"
  - "[[Module/packages.nix]]"
RECORDED_IN:
  - "[[Document/agents-md]]"
TAGGED:
  - "[[Topic/packaging]]"
---

packages.nix holds every `nix run .#<name>` package: the agents with this config (claude, codex, pi: each one's Home Manager module evaluated alone, its files linked into ~/.local/state/nix-run/<name>) and the programs packaged in pkgs/ (fnox, relate). Building one must need no secret, because CI pushes them to a public cache as check package-<name>. Add one only for another agent or another pkgs/ program; mention it in README.
