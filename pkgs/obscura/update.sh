#!/usr/bin/env bash
# Point pkgs/obscura at an upstream release: the latest, or the version given
# (e.g. `update.sh 0.2.8`). The hashes come from the release's SHA256SUMS
# (unsigned, but fetched over HTTPS from the same release as the archives), so
# nothing large is downloaded; an archive it doesn't list is downloaded and
# hashed instead.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

version="${1:-}"
if [[ -z "$version" ]]; then
  # github.com/<repo>/releases/latest redirects to .../releases/tag/v<version>.
  url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/h4ckf0r0day/obscura/releases/latest)"
  version="${url##*/v}"
fi
version="${version#v}"

current="$(jq -r .version sources.json)"
echo "obscura $current -> $version"

base="https://github.com/h4ckf0r0day/obscura/releases/download/v$version"
sums="$(curl -fsSL "$base/SHA256SUMS" || true)"

sources="$(jq --arg version "$version" '.version = $version' sources.json)"
for system in $(jq -r '.platforms | keys[]' sources.json); do
  asset="$(jq -r --arg s "$system" '.platforms[$s].asset' sources.json)"
  hex="$(awk -v a="$asset" '$2 == a || $2 == "*" a { print $1; exit }' <<<"$sums")"
  if [[ -n "$hex" ]]; then
    hash="$(nix hash convert --hash-algo sha256 --to sri "$hex")"
  else
    hash="$(nix store prefetch-file --json "$base/$asset" | jq -r .hash)"
  fi
  echo "$system: $hash"
  sources="$(jq --arg s "$system" --arg h "$hash" '.platforms[$s].hash = $h' <<<"$sources")"
done

printf '%s\n' "$sources" >sources.json
