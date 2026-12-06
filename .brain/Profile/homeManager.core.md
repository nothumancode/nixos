---
type: Profile
class: homeManager
name: homeManager.core
path: modules/home/core.nix
INCLUDES:
  - "[[Module/modules/home/agent-browser.nix]]"
  - "[[Module/modules/home/claude.nix]]"
  - "[[Module/modules/home/direnv.nix]]"
  - "[[Module/modules/home/dotenvx.nix]]"
  - "[[Module/modules/home/fnox.nix]]"
  - "[[Module/modules/home/gh.nix]]"
  - "[[Module/modules/home/mcp.nix]]"
  - "[[Module/modules/home/neovim/default.nix]]"
  - "[[Module/modules/home/npm.nix]]"
  - "[[Module/modules/home/pi.nix]]"
  - "[[Module/modules/home/relate.nix]]"
  - "[[Module/modules/home/tmux/default.nix]]"
  - "[[Module/modules/home/wit.nix]]"
---

Portable Home Manager part: bash+zsh, git/gh, Neovim, tmux, Claude Code, pi, fnox, wit, npm, MCP servers, CLI tools (bat eza fd fzf jq ripgrep yazi zip; mise lazily, on first use). No secrets, services, user or OS assumptions; sandboxes use it alone.
