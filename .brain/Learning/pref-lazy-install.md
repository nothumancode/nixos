---
type: Learning
confirmed: 2026-12-07
kind: Preference
name: pref-lazy-install
status: superseded
title: Big tools that must reach every machine and sandbox are installed lazily, on first use
ABOUT:
  - "[[Host/sandbox]]"
  - "[[Profile/homeManager.core]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/performance]]"
  - "[[Topic/sandbox]]"
---

The user prefers lazy installation for big, seldom-used tools to keep sandbox activation fast and the image small. Bun and devenv use this in homeManager.core. The first run needs Nix on PATH and, behind Zscaler, a trusted CA in the container. The system or home closure includes only the launcher, not shell completions, man pages or the lazy build.
