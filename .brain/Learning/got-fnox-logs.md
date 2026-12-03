---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-fnox-logs
status: current
title: fnox proxy logs draw over TUIs; fnox has no flag to silence them
ABOUT:
  - "[[Command/fnox-verbose]]"
  - "[[Package/fnox]]"
  - "[[Tool/fnox]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/secrets]]"
  - "[[Topic/terminal]]"
---

pkgs/fnox wraps fnox so tracing is off by default (RUST_LOG set unless the user sets it or passes -v/--verbose). The first fix missed because fnox's bash integration called the unwrapped binary. The child process inherits the filter (matters for Rust programs). Debug: fnox --verbose proxy run -- pi.
