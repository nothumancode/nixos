---
type: Workflow
name: build
path: .github/workflows/build.yml
status: committed
trigger: push, pull_request, workflow_dispatch
BUILDS:
  - "[[Host/linux]]"
  - "[[Host/mini]]"
  - "[[Host/rodat]]"
  - "[[Host/sandbox]]"
  - "[[Host/studio]]"
NEEDS_SECRET:
  - "[[Secret/CACHIX_AUTH_TOKEN]]"
PUSHES_TO:
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/github-actions]]"
---

Builds every flake check on a runner of its system (Ubuntu x86_64-linux, macOS aarch64-darwin), skips what nixos-rodat already has, pushes the rest. Needs repo secret CACHIX_AUTH_TOKEN. Never hard-code configurations here.
