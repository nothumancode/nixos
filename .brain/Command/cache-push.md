---
type: Command
command: cache-push  [path]
name: cache-push
FOR:
  - "[[Cache/nixos-rodat.cachix.org]]"
  - "[[Module/modules/home/cachix.nix]]"
---

Upload the running system/HM generation (or ./result) to nixos-rodat; run after every successful rebuild; no sudo.
