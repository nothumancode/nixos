---
type: Learning
confirmed: 2026-12-09
kind: Preference
name: pref-per-project-tooling
status: current
title: |-
  The config stays small: what a project can bring itself goes in the project, not here
ABOUT:
  - "[[Document/agents-md]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Tool/direnv]]"
SUPERSEDES:
  - "[[Learning/pref-isolated-first]]"
  - "[[Learning/pref-lazy-install]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/packaging]]"
---

In the user's words (2026-12-08): "remove unecessary tooling that could be installed per project instead and I won't miss. Keep the agent harnesses." The config holds what every machine needs whatever the project: shells, git, the editor, the agents, secrets and Nix. Toolchains, package managers and project tools (Python, Node.js, uv, Bun, Rust, devenv, dotenvx, a database) come from the project's dev shell, which direnv loads; templates/ has starting points, and `nix run nixpkgs#<tool>` covers a tool needed once.

Before adding a tool here, say why a dev shell or nix run won't do. This comes before pref-same-tooling: a tool that is used, but only in projects, belongs to those projects. Nothing is installed lazily any more. On 2026-12-09 the user went further (dec-minimal-home): no language runtime or package manager on PATH at all, which the Home Manager build enforces, and only Claude Code and pi as agents, with no settings of ours beyond atuin's hooks and MCP server in Claude Code (dec-atuin-claude-code).
