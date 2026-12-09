---
type: Learning
confirmed: 2026-12-05
kind: Decision
name: dec-keep-neovim
status: superseded
title: Keep Neovim; Helix rejected
ABOUT:
  - "[[Tool/helix]]"
  - "[[Tool/neovim]]"
  - "[[Tool/typescript-language-server]]"
RECORDED_IN:
  - "[[Document/git-history]]"
TAGGED:
  - "[[Topic/editor]]"
  - "[[Topic/performance]]"
---

Helix is 30 MiB + 184 MiB grammars (263 MiB) vs ~65 MiB for Neovim with plugins and parsers; Helix keys differ from Vim, evil-helix is partial and stale; the language servers are needed either way. Neovim closure cut from 930.7 to 549.3 MiB instead: vtsls -> typescript-language-server (same engine, -240 MiB incl. a second Node), waylandSupport = false (no wl-clipboard), Rust tools dropped.

No vim beside it either: the user asked why vim when Neovim is there (2026-12-05), so NixOS (modules/nixos.nix) no longer installs it; root keeps NixOS's nano.
