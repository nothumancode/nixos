---
type: Command
command: bash .agents/skills/machine-setup/scripts/doctor.sh [--no-eval]
name: doctor
FOR:
  - "[[Tool/nix]]"
---

Machine status, ~30 s, changes nothing, never prints secrets; lines are STATUS ITEM DETAIL with ok/todo/warn/skip.
