---
type: Learning
confirmed: 2026-12-03
kind: Preference
name: pref-auto-update
status: current
title: Packages and flake inputs should stay up to date automatically, overnight
ABOUT:
  - "[[Workflow/update-package]]"
  - "[[Workflow/update-pkgs]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/packaging]]"
---

Every pkgs/<name> has update.sh. update-pkgs.yml runs them and `nix flake update` every night (02:17 UTC), builds what each changes, pushes it to nixos-rodat and opens or refreshes one PR per update (branch update/<name>), so a morning `rebuild` mostly downloads.

The user merges those PRs; agents leave them. Chosen 2026-12-03 when the user left the decisions to the agent: the PRs are the user's review of what changes on their machines.
