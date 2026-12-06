---
type: Package
name: obscura
path: pkgs/obscura
source: upstream release binaries (-stealth archives)
status: uncommitted (2026-12-06)
update: pkgs/obscura/update.sh
PROVIDES:
  - "[[Tool/obscura]]"
---

nixpkgs lagged (0.2.2 when upstream had 0.2.8): upstream's render+stealth release binaries instead, the glibc build patched on Linux. Lazy in agent-browser, so CI's package-obscura check is what puts it in our cache.
