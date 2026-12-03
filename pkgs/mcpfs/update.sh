#!/usr/bin/env bash
# Point pkgs/mcpfs at the latest commit on upstream's main branch, or at the
# commit or branch given (e.g. `update.sh 48b359f59fb5...`), by rewriting
# sources.json. Upstream publishes no releases or tags, so the version is
# 0-unstable-<commit date>, as in nixpkgs.
#
# The source is prefetched here, by this Nix client, and not by a build with a
# placeholder hash (as nix-update does): with a placeholder, nixpkgs' fetchurl
# trusts only its own CA bundle, which fails behind Zscaler. cargoHash does come
# from such a build, of the vendored crates, which works. Run it on Linux:
# those crates are fetched for x86_64-linux.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

repo=openai/mcpfs
ref="${1:-HEAD}"

prefetch="$(nix flake prefetch --json "github:$repo/$ref")"
rev="$(jq -r .locked.rev <<<"$prefetch")"
hash="$(jq -r .hash <<<"$prefetch")"
version="0-unstable-$(jq -r '.locked.lastModified | strftime("%Y-%m-%d")' <<<"$prefetch")"

current="$(jq -r .rev sources.json)"
echo "mcpfs $(jq -r .version sources.json) ($current) -> $version ($rev)"
if [[ "$rev" == "$current" ]]; then
  echo "already at $rev"
  exit 0
fi

# Keep the old pin if anything below fails.
backup="$(mktemp)"
cp sources.json "$backup"
trap 'cp "$backup" sources.json; echo "update failed; sources.json unchanged" >&2' ERR

jq --arg version "$version" --arg rev "$rev" --arg hash "$hash" \
  '.version = $version | .rev = $rev | .hash = $hash | .cargoHash = ""' \
  sources.json >sources.json.new
mv sources.json.new sources.json

# With no cargoHash, the vendored crates' build fails and names their hash.
log="$(nix build --no-link "../..#packages.x86_64-linux.mcpfs.cargoDeps" 2>&1)" || true
cargoHash="$(awk '$1 == "got:" { print $2; exit }' <<<"$log")"
if [[ -z "$cargoHash" ]]; then
  printf '%s\n' "$log" >&2
  false
fi
echo "cargoHash: $cargoHash"

jq --arg cargoHash "$cargoHash" '.cargoHash = $cargoHash' sources.json >sources.json.new
mv sources.json.new sources.json
trap - ERR
rm -f "$backup"
