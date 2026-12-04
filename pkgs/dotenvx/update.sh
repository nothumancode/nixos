#!/usr/bin/env bash
# Point pkgs/dotenvx at a dotenvx release with the features in sources.json:
# upstream's default build with `add` and without `remove`, as
# `dotenvx install --add armor,1password,protect --remove telemetry` makes it.
# The version is the one upstream's installer installs by default, or the one
# given (e.g. `update.sh 3.0.0-rc2`). That default,
# install.dotenvx.com/install/VERSION, includes release candidates.
#
# install.dotenvx.com publishes only its default and armor builds. Any other
# set of features is compiled on request for a logged-in account (a few
# minutes per platform) and isn't published, so this script copies each build
# to a release of this repository (`repo` in sources.json, tag
# dotenvx-v<version>), which the package fetches. It needs:
#   DOTENVX_TOKEN  from `dotenvx login`, then `dotenvx token --unmask`; read
#                  from fnox when unset (`fnox set DOTENVX_TOKEN`).
#   gh             logged in to github.com with write access to the repository.
# Neither is needed when sources.json is already current.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

origin=https://install.dotenvx.com
repo="$(jq -r .repo sources.json)"

version="${1:-}"
if [[ -z "$version" ]]; then
  version="$(curl -fsS "$origin/install/VERSION")"
fi
version="${version#v}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] ||
  { echo "not a version: $version" >&2; exit 1; }

# The build's name: its feature IDs, sorted and joined with hyphens, as
# upstream's installer names it. Features the added ones require are added
# (Armor and Install require Auth).
build="$(curl -fsS "$origin/install/releases/download/v$version/catalog.json" |
  jq -r --slurpfile s sources.json '
    def ids($c; $names): $names | map(. as $n
      | [$c.features[] | select(.feature == $n) | .id]
      | if length == 0 then error("no feature \($n) in dotenvx \($c.version)") else .[0] end);
    . as $c
    | $c.builds.default + ids($c; $s[0].add) - ids($c; $s[0].remove)
    | . + [.[] as $id | $c.features[] | select(.id == $id) | (.requires // [])[]]
    | unique | join("-")')"
[[ "$build" =~ ^[a-z0-9]{1,2}(-[a-z0-9]{1,2})*$ ]] || { echo "bad build: $build" >&2; exit 1; }

echo "dotenvx $(jq -r '"\(.version) (\(.build))"' sources.json) -> $version ($build)"
if [[ "$(jq -r '"\(.version) \(.build)"' sources.json)" == "$version $build" ]]; then
  echo "up to date"
  exit 0
fi

tag="dotenvx-v$version"
asset() { echo "dotenvx-$version-$1-$build.tar.gz"; }
systems="$(jq -r '.platforms | keys[]' sources.json)"
platform() { jq -r --arg s "$1" '.platforms[$s].platform' sources.json; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Archives already in the release (from an earlier run) are kept.
released="$(gh release view "$tag" --repo "github.com/$repo" --json assets --jq '.assets[].name' 2>/dev/null || true)"
missing=()
for system in $systems; do
  grep -qxF "$(asset "$(platform "$system")")" <<<"$released" || missing+=("$system")
done

if ((${#missing[@]})); then
  token="${DOTENVX_TOKEN:-$(fnox get DOTENVX_TOKEN 2>/dev/null || true)}"
  [[ -n "$token" ]] || {
    echo "dotenvx $version ($build) needs custom builds: run pkgs/dotenvx/update.sh where DOTENVX_TOKEN is set or in fnox (from \`dotenvx login\`, then \`dotenvx token --unmask\`) and gh can write to $repo" >&2
    exit 1
  }
  # The token goes in through stdin, not curl's arguments.
  api() { printf 'Authorization: Bearer %s\n' "$token" | curl -H @- -fsS --max-time 30 -H 'Accept: text/plain' "$@"; }

  # Request every build first: Forge builds them side by side.
  declare -A request
  for system in "${missing[@]}"; do
    os_arch="$(platform "$system")"
    reply="$(api "$origin/api/install/request" --data-urlencode "os=${os_arch%%-*}" \
      --data-urlencode "arch=${os_arch#*-}" --data-urlencode "version=$version" \
      --data-urlencode "build=$build")"
    [[ "$reply" == "ins_"*" $(asset "$os_arch")" ]] || { echo "unexpected reply: $reply" >&2; exit 1; }
    request[$system]="${reply%% *}"
    echo "$system: building $(asset "$os_arch") (${request[$system]})"
  done

  # Each took about 4 minutes for 3.0.0-rc2. Like upstream's installer, wait
  # through any other status (building, ...) and failed requests.
  deadline=$((SECONDS + 1200))
  for system in "${missing[@]}"; do
    name="$(asset "$(platform "$system")")"
    url="$origin/api/install/request/${request[$system]}"
    while :; do
      status="$(api "$url" || true)"
      case "$status" in "completed "* | failed | canceled | expired) break ;; esac
      ((SECONDS < deadline)) || { echo "$system: timed out waiting for $name" >&2; exit 1; }
      sleep 10
    done
    [[ "$status" == "completed $name" ]] || { echo "$system: build $status" >&2; exit 1; }
    echo "$system: built"
    api --max-time 300 -o "$tmp/$name" "$url/download"
    api -o "$tmp/$name.sha256" "$url/download.sha256"
    (cd "$tmp" && sha256sum -c --strict "$name.sha256")
  done

  if ! gh release view "$tag" --repo "github.com/$repo" >/dev/null 2>&1; then
    prerelease=()
    [[ "$version" == *-* ]] && prerelease=(--prerelease)
    gh release create "$tag" --repo "github.com/$repo" "${prerelease[@]}" --latest=false \
      --title "dotenvx $version" --notes "dotenvx $version, built by install.dotenvx.com with \
features other than its default and armor builds, for pkgs/dotenvx (pkgs/dotenvx/update.sh). \
Each archive is named by its feature IDs (catalog.json at \
$origin/install/releases/download/v$version/catalog.json) and has its .sha256 beside it.

dotenvx is BSD-3-Clause, copyright (c) 2024 Scott Motte: see LICENSE." \
      LICENSE
  fi
  files=()
  for system in "${missing[@]}"; do
    name="$(asset "$(platform "$system")")"
    files+=("$tmp/$name" "$tmp/$name.sha256")
  done
  gh release upload "$tag" --repo "github.com/$repo" --clobber "${files[@]}"
fi

sources="$(jq --arg v "$version" --arg b "$build" '.version = $v | .build = $b' sources.json)"
for system in $systems; do
  name="$(asset "$(platform "$system")")"
  if [[ ! -f "$tmp/$name.sha256" ]]; then
    gh release download "$tag" --repo "github.com/$repo" --dir "$tmp" --pattern "$name.sha256"
  fi
  hex="$(awk -v a="$name" '$2 == a { print $1; exit }' "$tmp/$name.sha256")"
  [[ "$hex" =~ ^[0-9a-f]{64}$ ]] || { echo "no checksum for $name" >&2; exit 1; }
  hash="$(nix hash convert --hash-algo sha256 --to sri "$hex")"
  echo "$system: $hash"
  sources="$(jq --arg s "$system" --arg h "$hash" '.platforms[$s].hash = $h' <<<"$sources")"
done

printf '%s\n' "$sources" >sources.json
