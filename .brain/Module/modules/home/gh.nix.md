---
type: Module
classes:
  - homeManager
feature: gh
name: modules/home/gh.nix
status: committed
CONFIGURES:
  - "[[Tool/gh]]"
  - "[[Tool/git]]"
NEEDS_SECRET:
  - "[[Secret/GH_TOKEN]]"
  - "[[Secret/GITHUB_ENTERPRISE_TOKEN]]"
---

gh + git with one identity per GitHub host, picked from the remote URL (hasconfig:remote.*.url); gh as git credential helper for github.com, leadforensics.ghe.com and gist.github.com. Tokens stay out of Nix.
