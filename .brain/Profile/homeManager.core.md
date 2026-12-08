---
type: Profile
class: homeManager
name: homeManager.core
path: modules/home/core.nix
status: current
INCLUDES:
  - "[[Module/modules/home/claude.nix]]"
  - "[[Module/modules/home/codex.nix]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/fnox.nix]]"
  - "[[Module/modules/home/gh.nix]]"
  - "[[Module/modules/home/neovim/default.nix]]"
  - "[[Module/modules/home/npm.nix]]"
  - "[[Module/modules/home/pi.nix]]"
  - "[[Module/modules/home/relate.nix]]"
---

The portable Home Manager part, modules/home/core.nix: bash and zsh, git/gh, Neovim, Claude Code, Codex, pi, fnox, relate, wit, npm, direnv, fzf and a few CLI tools (fd, jq, ripgrep, python3, uv, wget, zip). No secrets, services, user or OS assumptions; sandboxes use it alone. The name is from the dendritic layout, gone since 2026-12-08.
