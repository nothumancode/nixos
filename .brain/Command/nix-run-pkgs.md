---
type: Command
command: nix run github:nothumancode/nixos#<pi|claude|neovim|tmux|fnox|relate|mcpfs> -- <args>
name: nix-run-pkgs
FOR:
  - "[[Module/modules/flake/home-packages.nix]]"
---

Run a program with this config without Home Manager (.#name locally).
