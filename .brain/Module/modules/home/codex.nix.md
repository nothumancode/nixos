---
type: Module
classes:
  - homeManager
name: modules/home/codex.nix
run: nix run .#codex
status: committed
---

Codex from llm-agents, with its model settings. The package keeps its state in ~/.local/state/nix-run/codex.
