---
type: Package
name: fnox
path: pkgs/fnox
source: upstream release binaries (static Linux build, Apple-silicon build)
status: removed 2026-12-09
update: pkgs/fnox/update.sh [version], then rebuild
PROVIDES:
  - "[[Tool/fnox]]"
---

Seconds to install, 66 MB vs 155 MB; Linux build lacks only FIDO2. Installs the upstream executable directly.
