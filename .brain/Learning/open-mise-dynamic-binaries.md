---
type: Learning
confirmed: 2026-12-04
kind: Open
name: open-mise-dynamic-binaries
status: open
title: |-
  Tools mise downloads don't run on NixOS or in the sandbox image: no dynamic loader
ABOUT:
  - "[[Host/rodat]]"
  - "[[Host/sandbox]]"
  - "[[Tool/mise]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/sandbox]]"
---

Checked 2026-12-04. On NixOS (rodat) /lib64/ld-linux-x86-64.so.2 is NixOS's stub, and mise detects NixOS and defaults all_compile to true, so `mise exec node@22` compiles from source (and failed: no python). In the sandbox image there is no /lib64 loader at all: node installs but fails with "No such file or directory". The Macs and other Linux are fine.

Likely fix, not yet chosen by the user: programs.nix-ld.enable in nixos.base plus MISE_ALL_COMPILE=false on NixOS, and nix-ld as the image's /lib64 loader with NIX_LD/NIX_LD_LIBRARY_PATH in hosts/sandbox. Delete this once decided.
