---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-zscaler-option
status: current
title: zscaler.enable stays an option
ABOUT:
  - "[[Module/modules/zscaler/default.nix]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/tls]]"
---

Strict dendritic style would be "import the module to enable"; kept as an option to avoid a behaviour change. The Macs aren't behind Zscaler and darwin.base doesn't support it.
