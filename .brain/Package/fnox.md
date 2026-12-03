---
type: Package
name: fnox
path: pkgs/fnox
source: upstream release binaries (static Linux build, Apple-silicon build)
status: committed
update: pkgs/fnox/update.sh [version], then rebuild
PROVIDES:
  - "[[Tool/fnox]]"
---

Seconds to install, 66 MB vs 155 MB; Linux build lacks only FIDO2. Wrapper keeps fnox tracing off unless --verbose or RUST_LOG is set.
