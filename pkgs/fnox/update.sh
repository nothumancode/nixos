#!/usr/bin/env bash
# Point pkgs/fnox at an upstream release: the latest, or the version given
# (e.g. `update.sh 1.51.0`). Downloads each platform's archive to hash it.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

version="${1:-}"
if [[ -z "$version" ]]; then
  # github.com/<repo>/releases/latest redirects to .../releases/tag/v<version>.
  url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/jdx/fnox/releases/latest)"
  version="${url##*/v}"
fi
version="${version#v}"

current="$(jq -r .version sources.json)"
echo "fnox $current -> $version"

sources="$(jq --arg version "$version" '.version = $version' sources.json)"
for system in $(jq -r '.platforms | keys[]' sources.json); do
  target="$(jq -r --arg s "$system" '.platforms[$s].target' sources.json)"
  url="https://github.com/jdx/fnox/releases/download/v$version/fnox-$target.tar.gz"
  hash="$(nix store prefetch-file --json "$url" | jq -r .hash)"
  echo "$system: $hash"
  sources="$(jq --arg s "$system" --arg h "$hash" '.platforms[$s].hash = $h' <<<"$sources")"
done

printf '%s\n' "$sources" >sources.json
