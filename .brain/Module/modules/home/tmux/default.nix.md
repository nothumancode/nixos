---
type: Module
classes:
  - homeManager
name: modules/home/tmux/default.nix
run: nix run .#tmux
status: removed 2026-12-08
CONFIGURES:
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
  - "[[Tool/tmux]]"
---

tmux around Neovim and agents: Geist theme, Ctrl+h/j/k/l across Neovim and panes, agent status (Claude hooks, pi extension), project sessions (prefix f / t), resurrect+continuum, OSC 52 + WSL clipboard. Package runs tmux -L nix-run.
