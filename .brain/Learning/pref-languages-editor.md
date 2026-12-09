---
type: Learning
confirmed: 2026-12-09
kind: Preference
name: pref-languages-editor
status: current
title: Python, TypeScript, Nix, Bash; a light editor with completion and format-on-save
ABOUT:
  - "[[Module/modules/home/micro/default.nix]]"
  - "[[Tool/micro]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/editor]]"
---

The user works in Python, TypeScript, Nix and Bash. Earlier they wanted Vim keys, LSP, completion and format-on-save in little space (Neovim, until 2026-12-09). On 2026-12-09 they asked for less: "Change to a lighter editor. I just need syntax highlighting and ideally formatters and completions for nix, python, typescript and bash", then "Unless you can find something like micro or nano with some niceties while still being tiny… if not, yes leave it as plain nano". So the editor is micro with language servers (modules/home/micro); Vim keys weren't asked for. Rust tools stay out (rustfmt pulled ~1.9 GB); Rust projects bring their own.
