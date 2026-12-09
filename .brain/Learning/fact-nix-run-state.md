---
type: Learning
confirmed: 2026-12-08
kind: Fact
name: fact-nix-run-state
status: superseded
title: How the nix run packages keep state
ABOUT:
  - "[[Command/nix-run-pkgs]]"
  - "[[Module/modules/home/claude.nix]]"
  - "[[Module/modules/home/neovim/default.nix]]"
  - "[[Module/modules/home/pi.nix]]"
  - "[[Module/modules/home/tmux/default.nix]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/packaging]]"
---

claude, codex and pi each use ~/.local/state/nix-run/<name> as their config directory (CLAUDE_CONFIG_DIR, CODEX_HOME, PI_CODING_AGENT_DIR): this config's files are linked in on every start, stale store links are removed first, and what the agent writes there (login, sessions) stays. Sign in again there.
