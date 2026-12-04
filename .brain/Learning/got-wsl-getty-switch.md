---
type: Learning
confirmed: 2026-12-04
kind: Gotcha
name: got-wsl-getty-switch
status: current
title: nh os switch fails (status 4) on rodat when getty@tty1 is in the failed state
ABOUT:
  - "[[Host/rodat]]"
  - "[[Tool/nixos-wsl]]"
  - "[[Tool/wsl]]"
TAGGED:
  - "[[Topic/wsl]]"
---

On WSL, agetty on tty1 is killed by SIGHUP as soon as it starts, so getty@tty1 can hit its start limit and stay failed (seen 2026-12-04, also on 2026-12-02 and 12-03). switch-to-configuration then reports it as a failed unit and exits 4: the new system is active but nh doesn't add the generation, so a restart of WSL would boot the old one. Fix: `sudo systemctl reset-failed getty@tty1.service`, then run the switch again; it then started and stayed up.
