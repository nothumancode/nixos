---
type: Learning
confirmed: 2026-12-04
kind: Decision
name: dec-op-cli
status: superseded
title: op is Windows' op.exe on WSL and the standard 1Password CLI on other Linux and the Macs (modules/1password.nix)
ABOUT:
  - "[[Host/rodat]]"
  - "[[Module/modules/1password.nix]]"
  - "[[Profile/darwin.base]]"
  - "[[Profile/homeManager.standalone]]"
  - "[[Profile/nixos.base]]"
  - "[[Tool/1password]]"
  - "[[Tool/dotenvx]]"
  - "[[Tool/wsl]]"
TAGGED:
  - "[[Topic/macos]]"
  - "[[Topic/secrets]]"
  - "[[Topic/wsl]]"
---

For dotenvx's 1password commands the user chose (2026-12-04) "whatever makes more sense in WSL for op. Standard cli for linux and darwin". On WSL that is a wrapper named op that runs Windows' op.exe (WinGet's, found under /mnt/c/Users/*/AppData/Local/Microsoft/WinGet/Links or on the Windows PATH), because the 1Password app runs on Windows and only op.exe signs in through it (Windows Hello); a Linux op there would need a separate sign-in. Windows programs see only the variables WSLENV names, so the wrapper adds every OP_* variable to it.

Elsewhere it is nixpkgs' _1password-cli: NixOS's programs._1password (a setgid onepassword-cli wrapper, which the Linux app requires), nix-darwin's programs._1password (copied to /usr/local/bin/op, the only place the Mac app accepts), and a plain package in homeManager.standalone. It stays out of homeManager.core because it needs a login. The Macs get it on their next rebuild; the user asked for it there, after earlier saying not to touch them.
