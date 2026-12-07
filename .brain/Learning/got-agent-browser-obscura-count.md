---
type: Learning
confirmed: 2026-12-06
kind: Gotcha
name: got-agent-browser-obscura-count
status: superseded
title: agent-browser's `get count` always says 0 with Obscura; count with eval
ABOUT:
  - "[[Module/modules/home/agent-browser.nix]]"
  - "[[Tool/agent-browser]]"
  - "[[Tool/obscura]]"
TAGGED:
  - "[[Topic/agents]]"
---

Obscura's CDP sends JavaScript numbers as floats (30.0) where Chrome sends integers, and agent-browser 0.45.0 reads the count with as_i64() (cli/src/native/element.rs, get_element_count), which yields nothing for a float, so it reports 0. Seen with Obscura 0.2.2 and 0.2.8 on news.ycombinator.com (.athing: 0, eval and Chrome: 30). Snapshot heading levels go through the same as_i64. The skill tells agents to count with `eval "document.querySelectorAll('<selector>').length"`. Not reported upstream yet (either side could fix it).
