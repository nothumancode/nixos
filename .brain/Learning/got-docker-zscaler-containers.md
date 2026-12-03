---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-docker-zscaler-containers
status: current
title: HTTPS inside containers fails behind Zscaler
ABOUT:
  - "[[Tool/docker]]"
  - "[[Tool/zscaler]]"
TAGGED:
  - "[[Topic/docker]]"
  - "[[Topic/tls]]"
---

Image pulls work (dockerd trusts the system bundle), but builds/downloads inside a container need the Zscaler root in the image; the Nix config can't fix that.
