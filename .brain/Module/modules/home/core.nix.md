---
type: Module
classes:
  - homeManager
name: modules/home/core.nix
status: uncommitted (2026-12-09)
---

The portable Home Manager part, which sandboxes get alone: imports gh.nix and micro; Claude Code and pi from llm-agents; ripgrep, fd, jq; direnv with nix-direnv; bash and zsh; a build-time check that no language runtime or package manager is on PATH.
