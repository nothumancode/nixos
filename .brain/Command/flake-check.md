---
type: Command
command: nix flake check --no-build --all-systems
name: flake-check
FOR:
  - "[[Tool/nix]]"
---

Check every configuration on every platform evaluates; works from any machine.
