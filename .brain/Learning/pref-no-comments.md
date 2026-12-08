---
type: Learning
confirmed: 2026-12-08
kind: Preference
name: pref-no-comments
status: current
title: |-
  No comments in .nix files: the code speaks for itself and the reasons live in agent instruction files
ABOUT:
  - "[[Document/agents-md]]"
  - "[[Document/skill-config-notes]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/workflow]]"
---

In the user's words (2026-12-08): "the comments add a lot of visual noise to each file. I'd rather the .nix files are as comment-free as possible and any specific nuances are raised in agent instruction files (skills or AGENTS.md) so an agent can be aware of them and I can ask about them too. make the code speak for itself while reducing mine and an agent's cognitive load for reading it/iterate on it. It should avoid dependencies that are not explicit so things don't break unexpectedly and self-documenting."

How it was applied (the agent's reading): no comments in any .nix file, templates included; the reason behind a setting goes in the config-notes skill under the file's path, a template's in its AGENTS.md; what the code does is carried by names, let bindings, option descriptions and assertions; conv-explicit-dependencies covers the last sentence. The Lua, shell and markdown files were left as they were: the user named the .nix files.
