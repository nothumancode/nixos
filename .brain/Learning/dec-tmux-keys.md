---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-tmux-keys
status: superseded
title: tmux prefix Ctrl+a; no Alt bindings; agents not auto-restarted
ABOUT:
  - "[[Module/modules/home/tmux/default.nix]]"
  - "[[Tool/glazewm]]"
TAGGED:
  - "[[Topic/terminal]]"
---

Ctrl+Space is Neovim's completion key, so the prefix is Ctrl+a (Neovim increment becomes Ctrl+a Ctrl+a). GlazeWM owns Alt+h/j/k/l and Alt+1-9. resurrect restores Neovim but not agents: run claude -c / pi -c.
