#!/usr/bin/env bash
# Setup status of this machine for the ~/nixos config: one line per item,
#
#   STATUS  ITEM                     DETAIL
#
#   ok    done
#   todo  needs doing; SKILL.md has a section named after the ITEM
#   warn  works, but worth a look
#   skip  doesn't apply here, or waits on an earlier item
#   info  context
#
# It changes nothing (tools may refresh their own tokens) and never prints
# secret values. Exits 1 if anything is todo.
#
#   --no-eval   skip evaluating the config (saves ~30 s)
#
# Works before the config is applied: tools that aren't installed yet are
# reported as skip.
#
# No pipefail: `cmd | grep -q` would count cmd's SIGPIPE as a failure.
set -u

repo=${NIXOS_REPO:-$HOME/nixos}
eval_config=true
[[ ${1:-} == --no-eval ]] && eval_config=false

todos=0
line() {
  printf '%-4s  %-34s %s\n' "$1" "$2" "$3"
  if [[ $1 == todo ]]; then todos=$((todos + 1)); fi
}
have() { command -v "$1" >/dev/null 2>&1; }
# Network calls are time-limited, so an offline machine doesn't hang. timeout
# runs programs, not shell functions. macOS has no timeout until the config
# brings coreutils, so there the calls run unlimited.
limit() {
  if have timeout; then timeout "${DOCTOR_TIMEOUT:-25}" "$@"; else "$@"; fi
}
nixf() { nix --extra-experimental-features 'nix-command flakes' "$@"; }
export CLOUDSDK_CORE_DISABLE_PROMPTS=1

section() { printf '\n# %s\n' "$1"; }

# --- Platform -----------------------------------------------------------------

wsl=false
if [[ -n ${WSL_DISTRO_NAME:-} ]] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
  wsl=true
fi
nixos=false
[[ -e /etc/NIXOS ]] && nixos=true
darwin=false
[[ $(uname -s) == Darwin ]] && darwin=true
if $darwin; then
  os_name="macOS $(sw_vers -productVersion 2>/dev/null)"
else
  os_name=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unknown}")
fi
line info platform "$os_name$($wsl && echo " on WSL (${WSL_DISTRO_NAME:-?})"), $(uname -m), user $USER, host $(hostname)"

# --- Bootstrap ----------------------------------------------------------------
section Bootstrap

# User services (sops-nix, cns) run under systemd on Linux and launchd on macOS.
user_services=false
if $darwin; then
  user_services=true
  line ok user-services "launchd runs user agents"
elif [[ $(systemctl --user is-system-running 2>/dev/null) =~ ^(running|degraded|starting)$ ]]; then
  user_services=true
  line ok systemd-user "user services can run"
else
  line todo systemd-user "no systemd user manager (sops-nix needs one)"
fi

nix_ok=false
if have nix; then
  if ! limit nix --extra-experimental-features nix-command store info >/dev/null 2>&1; then
    line todo nix "$(nix --version 2>/dev/null) is installed, but the store/daemon isn't reachable"
  elif ! nix --extra-experimental-features nix-command config show experimental-features 2>/dev/null | grep -qw flakes; then
    nix_ok=true
    line todo nix "$(nix --version) works, but flakes aren't enabled (normal before the first switch; use NIX_CONFIG until then)"
  else
    nix_ok=true
    line ok nix "$(nix --version)"
  fi
else
  line todo nix "not installed"
fi

zscaler=false
if have curl; then
  probe=$(curl -sSv --max-time 15 -o /dev/null https://github.com 2>&1)
  rc=$?
  # Read the issuer without trusting it, in case verification failed.
  curl -skv --max-time 15 -o /dev/null https://github.com 2>&1 | grep -qi 'issuer:.*zscaler' && zscaler=true
  if ((rc == 0)); then
    if $zscaler; then line ok tls "Zscaler intercepts TLS, and the system trusts its root"
    else line ok tls "github.com verifies directly"; fi
  elif grep -qiE 'certificate|SSL' <<<"$probe"; then
    line todo tls "TLS to github.com fails verification$($zscaler && echo ": Zscaler, whose root isn't trusted yet")"
  else
    line warn tls "github.com unreachable (offline?); network checks below may fail"
  fi
else
  line skip tls "curl isn't installed"
fi

if [[ -d $repo/.git ]]; then
  line ok repo "$repo ($(git -C "$repo" remote get-url origin 2>/dev/null || echo 'no git yet'))"
else
  line todo repo "no checkout at $repo"
fi

# Does the daemon use every cache in modules/binary-caches/_caches.nix? Checked before
# the config, because on other distros they should be added before the first
# switch. The daemon ignores caches from users' own nix.conf.
caches_file=$repo/modules/binary-caches/_caches.nix
if ! $nix_ok || [[ ! -f $caches_file ]]; then
  line skip binary-caches "needs nix and the repo"
else
  caches=$(nixf eval --raw --file "$caches_file" --apply 'c: builtins.concatStringsSep "\n" (map (u: "${u} ${c.${u}}") (builtins.attrNames c))' 2>/dev/null)
  missing_caches=()
  while read -r url key; do
    [[ -n $url ]] || continue
    if ! grep -qsF "$url" /etc/nix/nix.conf /etc/nix/nix.custom.conf ||
      ! grep -qsF "$key" /etc/nix/nix.conf /etc/nix/nix.custom.conf; then
      missing_caches+=("$url")
    fi
  done <<<"$caches"
  if [[ -z $caches ]]; then
    line todo binary-caches "modules/binary-caches/_caches.nix doesn't evaluate"
  elif ((${#missing_caches[@]} == 0)); then
    line ok binary-caches "the daemon uses $(cut -d' ' -f1 <<<"$caches" | paste -sd' ')"
  elif $nixos || $darwin; then
    line todo binary-caches "/etc/nix/nix.conf lacks ${missing_caches[*]} (the config adds them: rebuild or first switch)"
  else
    line todo binary-caches "/etc/nix/nix.conf lacks ${missing_caches[*]} (or its key)"
  fi
fi

# Which configuration in the flake is this machine's, and is it what's running?
cfg=""
if ! $eval_config; then
  line skip config "--no-eval"
elif ! $nix_ok || [[ ! -d $repo ]]; then
  line skip config "needs nix and the repo"
else
  if $nixos; then
    names=$(nixf eval --json "$repo#nixosConfigurations" --apply builtins.attrNames 2>/dev/null)
    candidates=()
    for v in "${NH_OS_FLAKE:-}" "${NH_FLAKE:-}"; do [[ $v == *#* ]] && candidates+=("${v##*#}"); done
    candidates+=("$(hostname)")
    $wsl && candidates+=(rodat) # hosts/wsl; NixOS-WSL's hostname is "nixos"
  elif $darwin; then
    names=$(nixf eval --json "$repo#darwinConfigurations" --apply builtins.attrNames 2>/dev/null)
    candidates=()
    for v in "${NH_DARWIN_FLAKE:-}" "${NH_FLAKE:-}"; do [[ $v == *#* ]] && candidates+=("${v##*#}"); done
    candidates+=("$(hostname -s)")
  else
    names=$(nixf eval --json "$repo#homeConfigurations" --apply builtins.attrNames 2>/dev/null)
    candidates=("$USER@$(hostname)" "$USER")
  fi
  name=""
  for c in "${candidates[@]}"; do
    if grep -q "\"$c\"" <<<"$names"; then name=$c; break; fi
  done
  if [[ -z $name ]]; then
    line todo config "no entry for this machine in hosts/ (tried: ${candidates[*]}; have: $names)"
  elif $nixos || $darwin; then
    if $darwin; then
      cfg="darwinConfigurations.\"$name\""
      applied=$([[ -e /run/current-system/darwin-version ]] && echo true || echo false)
    else
      cfg="nixosConfigurations.\"$name\""
      applied=$([[ -e /etc/profiles/per-user/$USER/bin/nh ]] && echo true || echo false)
    fi
    want=$(nixf eval --raw "$repo#$cfg.config.system.build.toplevel.outPath" 2>/dev/null)
    current=$(readlink -f /run/current-system 2>/dev/null)
    if [[ -z $want ]]; then
      line todo config "#$name doesn't evaluate: run \`nix eval '$repo#$cfg.config.system.build.toplevel'\` for the error"
    elif [[ $want == "$current" ]]; then
      line ok config "running #$name, matching the repo"
    elif $applied; then
      line todo config "the running system differs from the repo's #$name: rebuild"
    else
      line todo config "#$name has never been applied: first switch"
    fi
  else
    cfg="homeConfigurations.\"$name\""
    want_system=$(nixf eval --raw "$repo#$cfg.pkgs.stdenv.hostPlatform.system" 2>/dev/null)
    this_system=$(nixf eval --impure --raw --expr builtins.currentSystem 2>/dev/null)
    want=$(nixf eval --raw "$repo#$cfg.activationPackage.outPath" 2>/dev/null)
    current=$(readlink -f "${XDG_STATE_HOME:-$HOME/.local/state}/home-manager/gcroots/current-home" 2>/dev/null)
    if [[ $want_system != "$this_system" ]]; then
      line todo config "entry \"$name\" is for $want_system, this machine is $this_system: add a machine entry"
    elif [[ -z $want ]]; then
      line todo config "\"$name\" doesn't evaluate: run \`nix eval '$repo#$cfg.activationPackage'\` for the error"
    elif [[ $want == "$current" ]]; then
      line ok config "running \"$name\", matching the repo"
    elif [[ -n $current ]]; then
      line todo config "the running generation differs from the repo's \"$name\": rebuild"
    else
      line todo config "\"$name\" has never been applied: first switch"
    fi
  fi

  if [[ -n $cfg ]]; then
    # nix-darwin has no system-level zscaler option; the Home Manager one counts.
    zscaler_option=config.zscaler.enable
    $darwin && zscaler_option="config.home-manager.users.\"$USER\".zscaler.enable"
    enabled=$(nixf eval "$repo#$cfg.$zscaler_option" 2>/dev/null)
    if $zscaler && [[ $enabled != true ]]; then
      line todo zscaler-config "this network uses Zscaler, but the machine's config doesn't set zscaler.enable"
    elif ! $zscaler && [[ $enabled == true ]]; then
      line info zscaler-config "zscaler.enable is set, but this network isn't intercepted (fine when off the work network)"
    fi
  fi
fi

if $nixos && systemctl cat "home-manager-$USER.service" >/dev/null 2>&1; then
  if systemctl is-failed --quiet "home-manager-$USER.service"; then
    line todo hm-activation "home-manager-$USER.service failed"
  else
    line ok hm-activation "home-manager-$USER.service didn't fail"
  fi
fi

# --- Logins -------------------------------------------------------------------
section Logins

if have gh; then
  # The hosts in modules/home/gh.nix.
  for host in github.com leadforensics.ghe.com; do
    if limit gh auth status --hostname "$host" >/dev/null 2>&1; then
      line ok "gh:$host" "logged in"
    else
      line todo "gh:$host" "not logged in"
    fi
  done
else
  line skip gh "not installed yet (comes with the config)"
fi

if have gcloud; then
  account=$(gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null)
  if [[ -n $account ]] && limit gcloud auth print-access-token --verbosity=error >/dev/null 2>&1; then
    line ok gcloud "$account"
  else
    line todo gcloud "not logged in${account:+ (the login for $account no longer works)}"
  fi
  project=$(gcloud config get project 2>/dev/null)
  if [[ $project == default-rodat ]]; then
    line ok gcloud-project "default-rodat"
  else
    line todo gcloud-project "the default project is ${project:-unset}, not default-rodat"
  fi
  if limit gcloud auth application-default print-access-token >/dev/null 2>&1; then
    line ok adc "Application Default Credentials work"
  else
    line todo adc "no working Application Default Credentials (sops needs them)"
  fi
else
  line skip gcloud "not installed yet (comes with the config); for the first switch use nix shell nixpkgs#google-cloud-sdk"
fi

if have claude; then
  status=$(limit claude auth status 2>/dev/null)
  if grep -q '"loggedIn": *true' <<<"$status"; then
    line ok claude "logged in ($(sed -n 's/.*"authMethod": *"\([^"]*\)".*/\1/p' <<<"$status"))"
  else
    line todo claude "not logged in"
  fi
else
  line skip claude "not installed yet (comes with the config)"
fi

if have pi && have jq && [[ -r $HOME/.pi/agent/settings.json ]]; then
  # The providers of the default and enabled models in modules/home/pi.nix.
  providers=$(jq -r '[.defaultProvider // empty] + [.enabledModels[]? | split("/")[0]] | unique[]' "$HOME/.pi/agent/settings.json")
  for p in $providers; do
    state=$(limit pi auth check --provider "$p" --json 2>/dev/null | jq -r '.status // empty' 2>/dev/null)
    if [[ $state == ready ]]; then
      line ok "pi:$p" "ready"
    else
      line todo "pi:$p" "${state:-no answer}"
    fi
  done
else
  line skip pi "not installed yet (comes with the config)"
fi

# --- Secrets and services -----------------------------------------------------
section "Secrets and services"

env_file=$repo/secrets/env.yaml
if have sops && [[ -f $env_file ]]; then
  if limit sops decrypt "$env_file" >/dev/null 2>&1; then
    line ok kms "can decrypt secrets/ with GCP KMS"
  else
    line todo kms "can't decrypt secrets/env.yaml"
  fi
else
  line skip kms "needs sops (comes with the config) and the repo"
fi

secrets_dir=${XDG_CONFIG_HOME:-$HOME/.config}/sops-nix/secrets
# The sops-nix service: a systemd unit on Linux, a launchd agent on macOS.
sops_service=false
if $darwin; then
  [[ -e $HOME/Library/LaunchAgents/org.nix-community.home.sops-nix.plist ]] && sops_service=true
elif systemctl --user cat sops-nix.service >/dev/null 2>&1; then
  sops_service=true
fi
if ! $user_services; then
  line skip sops-nix "needs systemd-user"
elif $sops_service && [[ -f $env_file ]]; then
  missing=()
  total=0
  # Top-level keys of the sops file, as in modules/home/secrets.nix.
  for key in $(grep -E '^[^[:space:]#-][^:]*:' "$env_file" | cut -d: -f1 | grep -vx sops); do
    total=$((total + 1))
    [[ -r $secrets_dir/$key ]] || missing+=("$key")
  done
  if ((${#missing[@]} == 0)); then
    line ok sops-nix "$total/$total secrets in secrets/env.yaml decrypted"
  else
    line todo sops-nix "not decrypted: ${missing[*]}"
  fi
else
  line skip sops-nix "comes with the config"
fi

if have npm && [[ -r $secrets_dir/GHE_NPM_TOKEN ]]; then
  if GHE_NPM_TOKEN=$(<"$secrets_dir/GHE_NPM_TOKEN") limit npm view @engineering/common-types version >/dev/null 2>&1; then
    line ok npm-registry "npm.leadforensics.ghe.com accepts GHE_NPM_TOKEN"
  else
    line todo npm-registry "npm.leadforensics.ghe.com rejects GHE_NPM_TOKEN (or is unreachable)"
  fi
else
  line skip npm-registry "needs npm and the GHE_NPM_TOKEN secret"
fi

# Our binary cache (modules/home/cachix.nix). The token goes to curl on stdin,
# not in its arguments, where other processes could see it.
cachix_cache=https://nixos-rodat.cachix.org
cachix_ok=false
if have curl && [[ -r $secrets_dir/CACHIX_AUTH_TOKEN ]]; then
  if printf 'Authorization: Bearer %s\n' "$(<"$secrets_dir/CACHIX_AUTH_TOKEN")" |
    limit curl -sf -o /dev/null -H @- https://cachix.org/api/v1/user; then
    cachix_ok=true
    line ok cachix "cachix.org accepts CACHIX_AUTH_TOKEN"
  else
    line todo cachix "cachix.org rejects CACHIX_AUTH_TOKEN (or is unreachable)"
  fi
else
  line skip cachix "needs curl and the CACHIX_AUTH_TOKEN secret"
fi

if $nixos || $darwin; then
  running=$(readlink -f /run/current-system 2>/dev/null) running_what="system"
else
  running=$(readlink -f "${XDG_STATE_HOME:-$HOME/.local/state}/home-manager/gcroots/current-home" 2>/dev/null)
  running_what="Home Manager generation"
fi
if ! $cachix_ok || ! have cache-push || [[ -z $running ]]; then
  line skip cache-push "needs cachix and the config"
elif limit curl -sf -o /dev/null "$cachix_cache/$(basename "$running" | cut -d- -f1).narinfo"; then
  line ok cache-push "the running $running_what is in ${cachix_cache#https://}"
else
  line todo cache-push "the running $running_what isn't in ${cachix_cache#https://} yet"
fi

if $nixos; then
  if ! have docker; then
    line skip docker "comes with the config"
  elif limit docker info >/dev/null 2>&1; then
    engine=$(docker info --format '{{.OperatingSystem}}' 2>/dev/null)
    if $wsl && [[ $engine != NixOS* ]]; then
      line warn docker "the docker CLI talks to \"$engine\", not this distro's engine"
    else
      line ok docker "works without sudo ($engine)"
    fi
  elif id -nG "$USER" | grep -qw docker && ! id -nG | grep -qw docker; then
    line todo docker-group "$USER is in the docker group, but this login session started before that"
  else
    line todo docker "\`docker info\` fails"
  fi
else
  line skip docker "the config only manages Docker on NixOS (on macOS, install Docker Desktop or OrbStack yourself)"
fi

# --- Extras -------------------------------------------------------------------
section Extras

if ! have cns; then
  line skip cns "comes with the config"
elif ! $user_services; then
  line skip cns "needs systemd-user"
elif ! $darwin && ! systemctl --user is-active --quiet cns 2>/dev/null; then
  line todo cns "cns.service (the paired-device daemon) isn't running"
elif limit cns doctor >/dev/null 2>&1; then
  line ok cns "daemon running; \`cns status\` lists pairings"
else
  line todo cns "\`cns doctor\` reports a problem"
fi

if have rex; then
  rex_bin=$(readlink -f "$(command -v rex)")
  if head -c 300 "$rex_bin" 2>/dev/null | grep -q '/mnt/'; then
    if limit rex whoami --json >/dev/null 2>&1; then
      line ok rex "reaches the Rex server on Windows"
    else
      line todo rex "can't reach the Rex server on Windows"
    fi
  else
    line ok rex "native Rex installed"
  fi
else
  line skip rex "comes with the config"
fi

if $wsl && have cmd.exe; then
  local_appdata=$(cd /mnt/c 2>/dev/null && cmd.exe /c 'echo %LOCALAPPDATA%' 2>/dev/null | tr -d '\r')
  user_fonts=$(wslpath "$local_appdata" 2>/dev/null)/Microsoft/Windows/Fonts
  if ls /mnt/c/Windows/Fonts "$user_fonts" 2>/dev/null | grep -qi '^GeistMonoNerdFont'; then
    line ok font-windows "GeistMono Nerd Font is installed on Windows"
  else
    line todo font-windows "GeistMono Nerd Font isn't installed on Windows (terminal icons)"
  fi
elif $darwin; then
  if compgen -G '/Library/Fonts/Nix Fonts/GeistMonoNerdFont*' >/dev/null; then
    line ok font "GeistMono Nerd Font is installed"
  else
    line skip font "comes with the config"
  fi
elif have fc-list; then
  if fc-list : family 2>/dev/null | grep -qi 'GeistMono Nerd'; then
    line ok font "GeistMono Nerd Font is installed"
  else
    line skip font "comes with the config"
  fi
fi

printf '\n%s\n' "$( ((todos == 0)) && echo "Nothing to do." || echo "$todos todo.")"
((todos == 0))
