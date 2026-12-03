---
type: Command
command: nix build .#sandbox-image && ./result | docker load
name: sandbox-test
FOR:
  - "[[Host/sandbox]]"
  - "[[Tool/docker]]"
---

Try the sandbox image locally.
