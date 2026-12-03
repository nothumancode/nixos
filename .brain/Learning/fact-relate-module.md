---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-relate-module
status: current
title: relate is in homeManager.core for the knowledge graph
ABOUT:
  - "[[Module/modules/home/relate.nix]]"
  - "[[Package/relate]]"
  - "[[Tool/relate]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/packaging]]"
---

modules/home/relate.nix installs the CLI (pkgs/relate) and its agent skill into each agent Home Manager configures (Claude Code, Codex, pi), with checks.relate-skill. It joined core on 2026-12-03 because .brain is read and written with it on every machine and in sandboxes; `brain` falls back to `nix run .#relate` where it isn't installed.
