---
type: Session
agent: claude
date: 2026-12-08
name: 2026-12-08-claude-simplification
request: |-
  Simplify this nixos setup: no dendritic layout unless it is worth its complexity, remove tooling that could be installed per project and won't be missed, keep the agent harnesses; preference for NixOS / nix-darwin + Home Manager.
started: 2026-12-08T10:00
PRODUCED:
  - "[[Learning/conv-ci-from-checks]]"
  - "[[Learning/conv-core-portable]]"
  - "[[Learning/conv-nix-run-package]]"
  - "[[Learning/conv-plain-layout]]"
  - "[[Learning/conv-program-source]]"
  - "[[Learning/conv-rebuild]]"
  - "[[Learning/conv-single-cache-list]]"
  - "[[Learning/dec-audit-defaults]]"
  - "[[Learning/dec-build-limits]]"
  - "[[Learning/dec-no-package-modules]]"
  - "[[Learning/dec-no-self-contained-flakes]]"
  - "[[Learning/dec-plain-layout]]"
  - "[[Learning/dec-remove-agent-browser-and-mise]]"
  - "[[Learning/dec-templates]]"
  - "[[Learning/dec-tooling-cut]]"
  - "[[Learning/dec-zscaler-option]]"
  - "[[Learning/fact-ci-setup-nix]]"
  - "[[Learning/fact-nix-fmt-tree]]"
  - "[[Learning/fact-nix-run-state]]"
  - "[[Learning/fact-relate-module]]"
  - "[[Learning/got-hm-backup]]"
  - "[[Learning/got-hostname-mismatch]]"
  - "[[Learning/got-refactor-drvpath]]"
  - "[[Learning/got-wsl-interop-flaky]]"
  - "[[Learning/open-templates-ci]]"
  - "[[Learning/pref-per-project-tooling]]"
  - "[[Learning/pref-same-tooling]]"
WORKED_ON:
  - "[[Module/flake.nix]]"
  - "[[Module/modules/caches.nix]]"
  - "[[Module/modules/common.nix]]"
  - "[[Module/modules/darwin.nix]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/machine.nix]]"
  - "[[Module/modules/nixos.nix]]"
  - "[[Module/packages.nix]]"
---

Replaced the dendritic flake-parts layout with a plain flake (dec-plain-layout, conv-plain-layout): flake.nix lists every machine and output; modules/common.nix, nixos.nix and darwin.nix are the system side; modules/home/core.nix and machine.nix import plain Home Manager modules; packages.nix holds the nix run packages. Dropped standalone Home Manager for other Linux. Cut tooling under pref-per-project-tooling (dec-tooling-cut): tmux, dotenvx and op, mcpfs, lazy bun and devenv, yazi, bat, eza, the module template, the Neovim and tmux packages. Updated CI, the machine-setup skill and doctor, README and AGENTS.md. Every configuration evaluates on both systems; both NixOS hosts, the sandbox image and all packages build on x86_64-linux; rodat was switched and pushed to the cache, and the doctor passes. Left uncommitted on feat/simplification. The Macs and the Beelink have not been built on their own hardware with it (open-macs-unbuilt, open-beelink-host).
