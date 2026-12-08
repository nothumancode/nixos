---
type: Learning
confirmed: 2026-12-08
kind: Convention
name: conv-config-notes
status: current
title: No comments in .nix files; the reasons are in the config-notes skill, changed with the code
ABOUT:
  - "[[Document/agents-md]]"
  - "[[Document/skill-config-notes]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/workflow]]"
---

Before changing a .nix file, read its section in .agents/skills/config-notes/SKILL.md. Say what the code does with a name, a let binding, an option with a description or lib.assertMsg; put why in that section, and delete the notes of code that goes. A template's notes go in its AGENTS.md (after "## This project"), which the new project keeps. Comments inside generated files (shell scripts, Lua, dg's #USAGE lines) are part of the program and stay, and so do the generated headers of hosts/beelink/hardware.nix and templates/bun/bun.nix.

To check that removing comments changed nothing: `nix-instantiate --parse` prints the same tree for the old and new file (compare them in the same directory, since it resolves relative paths).
