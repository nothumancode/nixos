---
type: Learning
confirmed: 2026-12-03
kind: Open
name: open-ghe-git-proxy
status: open
title: git over HTTPS to leadforensics.ghe.com through fnox proxy is unsolved
ABOUT:
  - "[[Secret/GITHUB_ENTERPRISE_TOKEN]]"
  - "[[Tool/fnox]]"
  - "[[Tool/git]]"
TAGGED:
  - "[[Topic/git]]"
  - "[[Topic/secrets]]"
---

Git sends the token inside Basic auth to the bare host, which the proxy doesn't swap; GHE also rejected it as Bearer. Plain gh login credentials work.
