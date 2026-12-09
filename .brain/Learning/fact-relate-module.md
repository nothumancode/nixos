---
type: Learning
confirmed: 2026-12-08
kind: Fact
name: fact-relate-module
status: superseded
title: relate is in core.nix for the knowledge graph
ABOUT:
  - "[[Module/modules/home/relate.nix]]"
  - "[[Package/relate]]"
  - "[[Tool/relate]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/packaging]]"
---

modules/home/relate.nix installs the CLI (pkgs/relate) and gives each agent Home Manager configures (Claude Code, Codex, pi) the skill bundled in the binary and four task guides pinned in pkgs/relate/skills.json. It is in core.nix because .brain is read and written with it on every machine and in sandboxes; `brain` falls back to `nix run .#relate` where it isn't installed. The lib.relateSkill flake output and the relate-skill checks went on 2026-12-08: nothing outside the repo used them, and every configuration builds the skills anyway.
