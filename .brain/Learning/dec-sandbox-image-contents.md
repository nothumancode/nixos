---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: dec-sandbox-image-contents
status: superseded
title: "Sandbox image: pinned pi npm packages, local nixpkgs registry, base tools"
ABOUT:
  - "[[Host/sandbox]]"
  - "[[Tool/pi]]"
TAGGED:
  - "[[Topic/sandbox]]"
---

pi's npm packages are fetched by Nix pinned by hash (pi starts in 0.9 s instead of installing for 16.5 s; no version drift). The global flake registry is off; `nixpkgs` is the image's own copy (same revision as the machines), so `nix run nixpkgs#x` is fast and offline, but other flakes need full refs like github:owner/repo. Nix build sandbox on, falling back where the kernel can't. grep/awk/find/tar/curl/ps added. Image ~1.7-1.9 GB.
