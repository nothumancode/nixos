---
type: Secret
name: DOTENVX_TOKEN
where: fnox global config (fnox.toml); not a GitHub secret
STORED_IN:
  - "[[Tool/fnox]]"
---

A dotenvx account token (from `dotenvx login`, then `dotenvx token --unmask`), used by pkgs/dotenvx/update.sh to request custom builds. It also gives access to the account's Armor keys.
