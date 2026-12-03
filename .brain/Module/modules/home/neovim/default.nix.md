---
type: Module
classes:
  - homeManager
feature: neovim
name: modules/home/neovim/default.nix
run: nix run .#neovim
status: committed
CONFIGURES:
  - "[[Tool/basedpyright]]"
  - "[[Tool/neovim]]"
  - "[[Tool/nixd]]"
  - "[[Tool/typescript-language-server]]"
  - "[[Tool/uv]]"
---

Neovim: Geist theme, LSP, completion, format-on-save; plugins and tools from nixpkgs (no lazy.nvim/Mason). programs.neovim.languageTools (off in sandboxes), nerdFont = true, waylandSupport = false. uv script support (:UvScriptSync).
