---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-templates
status: current
title: "Flake templates: what the user asked for, and the choices made for them"
ABOUT:
  - "[[Module/flake.nix]]"
  - "[[Tool/bun2nix]]"
  - "[[Tool/flake-parts]]"
  - "[[Tool/nixpkgs-python]]"
  - "[[Tool/uv]]"
  - "[[Workflow/templates]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/layout]]"
  - "[[Topic/packaging]]"
---

The user asked (2026-12-05) for templates/ with generic, dendritic module, uv on nixpkgs-python, bun, rust and dev-env templates. The module template went on 2026-12-08 with the dendritic layout; templates/default.nix lists the rest. Every template has an AGENTS.md telling agents that all tooling goes through Nix, pure where possible, and that agents choose tools and pure or impure themselves without asking the user, unless the user named a tool. Its shared part must stay identical across templates (check templates-agents-md).

Choices left to the agent: nixpkgs from the nixpkgs-unstable channel tarball on channels.nixos.org (CDN, Hydra-tested, no GitHub rate limit) rather than github:NixOS/nixpkgs; flake-parts in every template but generic, which is plain nixpkgs (the templates' own choice, unrelated to this flake's layout); three systems (x86_64-linux, aarch64-linux, aarch64-darwin); Python 3.14 by default, and the Python package set built from the nixpkgs that nixpkgs-python pins (glibc); nixpkgs-python cache in modules/caches.nix for every machine; Bun 1.4 checks types with bun check, so no typescript dependency (its 7.x pulled 15 platform binaries); rust-overlay reads rust-toolchain.toml, crane builds; templates ship no flake.lock, so new projects lock the latest inputs and CI runs weekly.
