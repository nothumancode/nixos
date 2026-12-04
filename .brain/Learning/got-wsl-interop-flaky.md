---
type: Learning
confirmed: 2026-12-04
kind: Gotcha
name: got-wsl-interop-flaky
status: current
title: |-
  Windows programs from WSL sometimes fail with "UtilAcceptVsock: accept4 failed 110"
ABOUT:
  - "[[Host/rodat]]"
  - "[[Module/modules/1password.nix]]"
  - "[[Tool/1password]]"
  - "[[Tool/wsl]]"
TAGGED:
  - "[[Topic/wsl]]"
---

On rodat (2026-12-04, load average about 13 from memsqld containers), about half of the runs of whoami.exe, and some of op.exe --version, failed at once with `<3>WSL (...) ERROR: UtilAcceptVsock:281: accept4 failed 110` and exit 1; the same command worked when run again. It isn't the op wrapper or a stale WSL_INTEROP: it also happened with a live socket and with the .exe called directly. Agent processes may also have WSL_INTEROP empty; modules/home/tmux/wsl-interop.sh's fix_wsl_interop sets a live one.

So a failing op (dotenvx 1password) or rex on WSL with this message needs a retry, not a fix. Don't make the wrapper retry by itself: op item create isn't idempotent.
