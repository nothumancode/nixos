---
type: Host
name: sandbox
output: homeConfigurations.sandbox, packages.x86_64-linux.sandbox-image
path: hosts/sandbox
platform: OCI image for Modal and Vercel
rebuild: "none: CI publishes the image on pushes to main"
status: tested on Vercel; untested on Modal
system: x86_64-linux
title: Sandbox image
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/ghcr]]"
  - "[[Tool/modal]]"
  - "[[Tool/vercel]]"
USES_PROFILE:
  - "[[Profile/homeManager.core]]"
---

modules/home/core.nix only, as root (hosts/sandbox/home.nix), pre-activated at build time (home-files linked as Home Manager would). Neovim language tools off. Published as ghcr.io/nothumancode/sandbox:<commit> and :latest. Secrets come from the platform as env vars.
