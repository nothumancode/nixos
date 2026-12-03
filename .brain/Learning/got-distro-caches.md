---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-distro-caches
status: current
title: On other distros, substituters must go in /etc/nix/nix.conf
ABOUT:
  - "[[Host/linux]]"
  - "[[Module/modules/binary-caches/default.nix]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/caching]]"
---

The daemon ignores substituters from untrusted users, so ~/.config/nix/nix.conf, NIX_CONFIG or --option don't work (Determinate Nix: /etc/nix/nix.custom.conf). The skill has a one-liner that renders _caches.nix.
