---
type: Learning
confirmed: 2026-12-09
kind: Decision
name: dec-zscaler-option
status: current
title: zscaler.enable stays an option, on NixOS only
ABOUT:
  - "[[Module/modules/zscaler/default.nix]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/tls]]"
---

modules/zscaler is imported by every NixOS host and does nothing until the host sets zscaler.enable (hosts/wsl.nix does), so the doctor can read the option and a host on another network just leaves it off. Since 2026-12-08 there is no Home Manager side: the system sets the session variables. A user service that makes TLS connections doesn't get them and must set its own (got-systemd-user-env); the cns daemon did, in hosts/wsl.nix, until cns was removed on 2026-12-09. The Macs aren't behind Zscaler and nix-darwin has no such option.
