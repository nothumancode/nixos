---
type: Command
command: fnox proxy run -- sh -c 'GH_TOKEN=$GITHUB_ENTERPRISE_TOKEN GH_HOST=leadforensics.ghe.com gh auth status'
name: ghe-gh-proxy
FOR:
  - "[[Secret/GITHUB_ENTERPRISE_TOKEN]]"
  - "[[Tool/fnox]]"
  - "[[Tool/gh]]"
---

Use gh against GHE through the fnox proxy.
