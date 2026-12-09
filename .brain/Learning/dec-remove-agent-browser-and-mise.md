---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-remove-agent-browser-and-mise
status: superseded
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

The user reversed the earlier browser module, standalone packages and managed skill. The old lazy mise launcher was removed too.

The user then requested mise again (2026-12-07), specifically the native Bash installer as a Nix module. It is imported by machine.nix, not core.nix: it runs at user activation, which the pre-activated sandboxes skip. Keep the upstream-generated Bash hook, not a hardcoded copy. Also a flake output on its own, homeManagerModules.mise. It survived the 2026-12-08 tooling cut because it had just been asked for.
