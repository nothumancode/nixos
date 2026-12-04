---
type: Learning
confirmed: 2026-12-04
kind: Gotcha
name: got-fnox-logs
status: current
title: fnox proxy logs draw over TUIs; fnox has no flag to silence them
ABOUT:
  - "[[Command/fnox-verbose]]"
  - "[[Package/fnox]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/fnox]]"
  - "[[Tool/pi]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/secrets]]"
  - "[[Topic/terminal]]"
---

pkgs/fnox wraps fnox so tracing is off by default (unless RUST_LOG is set or -v/--verbose is passed). The first fix missed because fnox's bash integration called the unwrapped binary. The child inherits the filter. Debug an opt-in proxy with fnox --verbose proxy run -- pi. Keep pi and claude themselves unwrapped: the proxy filters credentials from the child environment. The user removed the automatic launchers because agent shells need additional secrets.
