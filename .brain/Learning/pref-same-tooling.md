---
type: Learning
confirmed: 2026-12-05
kind: Preference
name: pref-same-tooling
status: current
title: |-
  Every machine has the same tooling: a tool on only some machines goes everywhere if used, or nowhere
ABOUT:
  - "[[Host/beelink]]"
  - "[[Profile/homeManager.core]]"
  - "[[Profile/nixos.base]]"
TAGGED:
  - "[[Topic/layout]]"
---

In the user's words (2026-12-05): "I want all my machines to feel the same and have the same tooling." A tool that only some machines have goes in homeManager.core (homeManager.machine if it needs a secret, login or service) when it is used, and is removed from every machine when it isn't. Big ones are lazy (pref-lazy-install). Platform necessities (mcpfs on Linux only, Docker Engine on NixOS, the Windows tools on WSL) and a machine's own desktop or hardware aren't tooling differences.

Use is measured on the machine that has the tool: real work in its shell history (atuin on the Beelink) and in agent transcripts (~/.claude/projects, ~/.pi/agent/sessions). `--help`, `doctor` or a single try don't count, nor a service that never worked. Evidence from one machine says nothing about a tool the other machines also have. First applied to the Beelink's old config: uv, python3 and bun went everywhere, vim left nixos.base, the rest wasn't ported.
