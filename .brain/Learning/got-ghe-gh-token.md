---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-ghe-gh-token
status: current
title: gh treats *.ghe.com like github.com
ABOUT:
  - "[[Command/ghe-gh-proxy]]"
  - "[[Secret/GITHUB_ENTERPRISE_TOKEN]]"
  - "[[Tool/fnox]]"
  - "[[Tool/gh]]"
TAGGED:
  - "[[Topic/git]]"
  - "[[Topic/secrets]]"
---

It uses GH_TOKEN/GITHUB_TOKEN for leadforensics.ghe.com; GH_ENTERPRISE_TOKEN only applies to GitHub Enterprise Server hosts. Through fnox proxy: GH_TOKEN=$GITHUB_ENTERPRISE_TOKEN GH_HOST=leadforensics.ghe.com gh ... (GH_HOST needed for auth status; github.com then fails in that process). fnox refuses to map one variable to two secrets.
