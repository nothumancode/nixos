---
type: Learning
confirmed: 2026-12-04
kind: Gotcha
name: got-fnox-logs
status: superseded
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

The user rejected both automatic and optional fnox launchers for pi and claude: the proxy filters the environment and agent shells need additional secrets. Do not reintroduce the launchers to quiet TUI logs. The fnox package also installs the release binary directly; logging and shell activation use upstream defaults.
