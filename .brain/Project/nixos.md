---
type: Project
checkout: ~/nixos (/home/rodat/nixos), user-owned
name: nixos
nixpkgs: nixos-unstable
repo: github.com/nothumancode/nixos
visibility: public
HAS_HOST:
  - "[[Host/linux]]"
  - "[[Host/mini]]"
  - "[[Host/rodat]]"
  - "[[Host/sandbox]]"
  - "[[Host/studio]]"
---

NixOS, nix-darwin and Home Manager configuration for rodat. Dendritic flake-parts layout: every .nix file under hosts/ and modules/ is a module loaded by import-tree. One config for NixOS-WSL, other Linux (standalone Home Manager), two Macs (nix-darwin) and Modal/Vercel sandbox images.
