---
type: Module
classes:
  - nixos
  - darwin
  - homeManager
feature: base, standalone
name: modules/1password.nix
status: uncommitted (2026-12-04)
CONFIGURES:
  - "[[Tool/1password]]"
---

The 1Password CLI, op, for dotenvx's 1password commands. NixOS-WSL: an op wrapper that runs Windows' op.exe through interop (passing OP_* via WSLENV). Other NixOS: programs._1password (setgid wrapper). Macs: nix-darwin programs._1password (/usr/local/bin/op). Other Linux: nixpkgs' _1password-cli in homeManager.standalone. Not in core: it needs a login.
