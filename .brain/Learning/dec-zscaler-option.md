---
type: Learning
confirmed: 2026-12-08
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

modules/zscaler is imported by every NixOS host and does nothing until the host sets zscaler.enable (hosts/wsl.nix does), so the doctor can read the option and a host on another network just leaves it off. Since 2026-12-08 there is no Home Manager side: the system sets the session variables. The cns daemon, a user service that doesn't get them, takes NODE_EXTRA_CA_CERTS from hosts/wsl.nix, the one host behind Zscaler, so modules/zscaler doesn't depend on the cns module. The Macs aren't behind Zscaler and nix-darwin has no such option.
