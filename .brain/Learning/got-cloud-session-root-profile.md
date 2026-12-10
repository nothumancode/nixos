---
type: Learning
confirmed: 2026-12-10
kind: Gotcha
name: got-cloud-session-root-profile
status: current
title: |-
  In a Claude Code cloud session, never change root's Nix profile: the Bash tool can end up depending on it
ABOUT:
  - "[[Tool/claude-code]]"
  - "[[Tool/home-manager]]"
  - "[[Tool/nix]]"
TAGGED:
  - "[[Topic/agents]]"
---

On 2026-12-09 a cloud session tested Home Manager activation as root (HOME pointed at a test home). Activation installed home-manager-path into root's Nix profile (/nix/var/nix/profiles/default), and Claude Code's Bash tool then ran under that profile's zsh. A later nix-env generation without it removed zsh, and every Bash, Monitor, Glob and Grep call failed with exit 127 (`exec: /nix/var/nix/profiles/default/bin/zsh: not found`) until the container restarted. So in a cloud session don't nix-env -i/-e, nix profile install or run a Home Manager activation as root; test with the generated files of the activation package instead (a scratch HOME, the files copied or linked from home-files).
