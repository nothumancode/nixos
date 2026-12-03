---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-docker-engine
status: current
title: Docker Engine inside NixOS, not Docker Desktop
ABOUT:
  - "[[Module/modules/docker.nix]]"
  - "[[Tool/docker]]"
  - "[[Tool/docker-desktop]]"
TAGGED:
  - "[[Topic/docker]]"
  - "[[Topic/wsl]]"
---

virtualisation.docker.enable works on NixOS-WSL with no workarounds (cgroup v2, DNS, Zscaler pulls, Windows localhost ports all tested). Docker Desktop on Windows serves the Mise distro; keep its WSL integration off for NixOS (both engines can't publish the same port).
