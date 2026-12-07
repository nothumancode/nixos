---
type: Learning
confirmed: 2026-12-07
kind: Decision
name: dec-remove-agent-browser-and-mise
status: current
title: agent-browser and Obscura stay removed; mise is native on machines, not lazy in core
ABOUT:
  - "[[Module/modules/home/mise.nix]]"
  - "[[Profile/homeManager.core]]"
  - "[[Tool/agent-browser]]"
  - "[[Tool/mise]]"
  - "[[Tool/obscura]]"
SUPERSEDES:
  - "[[Learning/dec-agent-browser]]"
  - "[[Learning/got-agent-browser-obscura-count]]"
  - "[[Learning/got-obscura-tls-roots]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/packaging]]"
---

The user reversed the earlier browser module, standalone packages and managed skill. The old lazy mise launcher was removed too; bun and devenv stay lazy.

The user then requested mise again, specifically the native Bash installer as a Nix module. Use machine, not core: it runs at user activation, which the pre-activated sandboxes skip. Keep the upstream-generated Bash hook, not a hardcoded copy.
