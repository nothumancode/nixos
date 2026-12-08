---
type: Session
agent: claude
date: 2026-12-08
name: 2026-12-08-claude-no-comments
request: |-
  The comments add visual noise: keep the .nix files as comment-free as possible, raise the nuances in agent instruction files (skills or AGENTS.md), make the code speak for itself, and avoid dependencies that are not explicit.
started: 2026-12-08T11:30
PRODUCED:
  - "[[Learning/conv-config-notes]]"
  - "[[Learning/conv-explicit-dependencies]]"
  - "[[Learning/dec-uv-no-python-downloads]]"
  - "[[Learning/got-bun-node-certs]]"
  - "[[Learning/pref-no-comments]]"
WORKED_ON:
  - "[[Document/agents-md]]"
  - "[[Document/readme]]"
  - "[[Document/skill-config-notes]]"
  - "[[Module/flake.nix]]"
  - "[[Module/modules/common.nix]]"
  - "[[Module/modules/darwin.nix]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/machine.nix]]"
  - "[[Module/modules/nixos.nix]]"
  - "[[Module/packages.nix]]"
---

Every comment left the .nix files (586 lines; parsed code proved identical with nix-instantiate --parse before any restructuring). Their reasons moved to a new skill, .agents/skills/config-notes, one section per file, and each template's notes to its AGENTS.md. Helpers got names that say what they do. Dependencies became explicit: host.user and host.configName are options instead of specialArgs, and modules import the modules whose options they set. The snapshot of every configuration was unchanged apart from derivation hashes (script text). Switched on rodat and pushed to the cache; the Macs and the Beelink only evaluated or built. Uncommitted on feat/simplification.
