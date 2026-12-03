---
type: Command
command: rebuild  (= nh os switch | nh darwin switch | nh home switch)
name: rebuild
FOR:
  - "[[Tool/nh]]"
---

Apply the config. If NH_FLAKE is empty in a stale shell: nh os switch ~/nixos#rodat. Override build limits once: rebuild -j 2 --cores 8.
