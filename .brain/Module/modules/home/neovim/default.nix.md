---
type: Module
classes:
  - homeManager
name: modules/home/neovim/default.nix
run: nix run .#neovim
status: removed 2026-12-09
CONFIGURES:
  - "[[Tool/basedpyright]]"
  - "[[Tool/neovim]]"
  - "[[Tool/nixd]]"
  - "[[Tool/typescript-language-server]]"
  - "[[Tool/uv]]"
---

Neovim: Geist theme, LSP, completion, format-on-save; plugins and tools from nixpkgs (no lazy.nvim/Mason). programs.neovim.languageTools (off in sandboxes), nerdFont = true, waylandSupport = false. uv script support (:UvScriptSync).
