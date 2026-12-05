---
type: Learning
confirmed: 2026-12-04
kind: Preference
name: pref-lazy-install
status: current
title: Big tools that must reach every machine and sandbox are installed lazily, on first use
ABOUT:
  - "[[Host/sandbox]]"
  - "[[Profile/homeManager.core]]"
  - "[[Tool/mise]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/performance]]"
  - "[[Topic/sandbox]]"
---

The user asked for mise everywhere, sandboxes included, with "lazy install preferred" (2026-12-04): sandbox activation speed and image size come first (pref-priorities), and mise's closure is ~700 MB. modules/home/_lazy.nix does it: `lazy "<nixpkgs attr>"` in home.packages gives a script that names the exact build without depending on it, realises it from the binary caches on first run (building from the same nixpkgs revision if no cache has it) and roots it in ~/.local/state/lazy/<program>.

Use it for other big, seldom-used tools rather than putting them in the profile. It needs Nix on PATH at first use and gives no completions or man pages; behind Zscaler, a container needs the CA for that first fetch (got-docker-zscaler-containers).
