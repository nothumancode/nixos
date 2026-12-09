---
type: Module
classes:
  - homeManager
name: modules/home/doppler.nix
CONFIGURES:
  - "[[Tool/doppler]]"
---

Installs the Doppler CLI on machines, not sandboxes. Login is outside Nix. Its dg helper was removed on 2026-12-09.
