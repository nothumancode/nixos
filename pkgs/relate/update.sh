#!/usr/bin/env bash
# Point pkgs/relate at an upstream release: the latest, or the version given
# (e.g. `update.sh 1.5.0`). The hashes come from the release's SHA256SUMS, which
# is checked first against upstream's signing key, as their installer does
# (distribution/install.sh in relatedb/relate), so nothing large is downloaded.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# Upstream's pinned release key; the signer identity and the signature
# namespace are both "relate-release".
signer=relate-release
signing_key='ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHgv/GHY5mtv/HopH/J/T7KrTT7eOVFEG2ueT4iRKwbK relate-release'

version="${1:-}"
if [[ -z "$version" ]]; then
  # github.com/<repo>/releases/latest redirects to .../releases/tag/v<version>.
  url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/relatedb/relate/releases/latest)"
  version="${url##*/v}"
fi
version="${version#v}"

current="$(jq -r .version sources.json)"
echo "relate $current -> $version"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
base="https://github.com/relatedb/relate/releases/download/v$version"
curl -fsSL -o "$tmp/SHA256SUMS" "$base/SHA256SUMS"
curl -fsSL -o "$tmp/SHA256SUMS.sig" "$base/SHA256SUMS.sig"
printf '%s %s\n' "$signer" "$signing_key" >"$tmp/allowed_signers"
ssh-keygen -Y verify -f "$tmp/allowed_signers" -I "$signer" -n "$signer" \
  -s "$tmp/SHA256SUMS.sig" <"$tmp/SHA256SUMS"
# The signed manifest names its release; refuse one replayed from another.
[[ "$(head -n1 "$tmp/SHA256SUMS")" == "# relate-release-version: v$version" ]] ||
  { echo "SHA256SUMS is not for v$version" >&2; exit 1; }

sources="$(jq --arg version "$version" '.version = $version' sources.json)"
for system in $(jq -r '.platforms | keys[]' sources.json); do
  asset="$(jq -r --arg s "$system" '.platforms[$s].asset' sources.json)"
  hex="$(awk -v a="$asset" '$2 == a { print $1; exit }' "$tmp/SHA256SUMS")"
  [[ -n "$hex" ]] || { echo "$asset is not in v$version's SHA256SUMS" >&2; exit 1; }
  hash="$(nix hash convert --hash-algo sha256 --to sri "$hex")"
  echo "$system: $hash"
  sources="$(jq --arg s "$system" --arg h "$hash" '.platforms[$s].hash = $h' <<<"$sources")"
done

printf '%s\n' "$sources" >sources.json
