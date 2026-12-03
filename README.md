# nixos

NixOS and Home Manager configuration for rodat. The same Home Manager setup
runs on NixOS hosts (including NixOS-WSL) and, standalone, on any other Linux
distribution with Nix.

```
flake.nix               nixosConfigurations (NixOS), homeConfigurations (other Linux), packages (pi)
hosts/wsl/              NixOS-WSL: WSL, Zscaler and the Windows Rex CLI
modules/nixos/          shared by every NixOS host: Nix, user, Home Manager, nh, Docker, fonts
modules/home/           shared by every machine: shell, git/gh, Neovim, tmux, Claude, pi, Rex, cns, wit, ...
modules/home/standalone.nix   only for Linux without NixOS
modules/zscaler/        opt-in trust for the Zscaler root CA (`zscaler.enable`)
modules/binary-caches.nix   the binary caches every machine pulls from; see Binary caches below
secrets/                sops files encrypted with GCP KMS (.sops.yaml); see Secrets below
.agents/skills/         instructions for coding agents (also linked from .claude/skills/)
.agents/ledger.md       what agents learned that the code doesn't show; see AGENTS.md
.github/workflows/      CI: builds every configuration and pushes it to the binary cache
```

After the first switch, `rebuild` applies changes: `nh os switch` on NixOS,
`nh home switch` elsewhere. Then `cache-push` uploads the result to our binary
cache. The checkout is expected at `~/nixos`.

## Set up a machine

Ask an agent. In `~/nixos`, start `claude` or `pi` and say "set up this
machine". The `machine-setup` skill checks what's missing, does what it can, and
hands you one step at a time: installing the config, Zscaler, GitHub, gcloud,
secrets, Claude, pi, Docker, fonts. Ask the same when a login or service seems
broken.

A new machine has neither the repo nor an agent yet. Either ask an agent on a
machine that has them ("walk me through setting up a new NixOS-WSL machine"), or
follow Bootstrap in [the skill](.agents/skills/machine-setup/SKILL.md#bootstrap).

## pi on any machine

```sh
nix run github:nothumancode/nixos#pi
```

runs pi with the settings, models and MCP servers in
`modules/home/pi/config.nix`, which Home Manager also uses, on any Linux or
Apple-silicon Mac with Nix, without installing this config. It keeps its own
agent directory, `~/.pi/nix-agent` (logins, sessions, npm packages), so it
leaves a pi already set up there alone; log in with
`nix run github:nothumancode/nixos#pi -- auth login <provider>`. Set
`PI_CODING_AGENT_DIR` to use another directory.

The repository is private, so Nix needs a GitHub token to fetch it, for example
`nix run --option access-tokens "github.com=$(gh auth token)" github:nothumancode/nixos#pi`.

## Secrets

`secrets/env.yaml` is encrypted with sops-nix. Each of its keys is exported as
the environment variable of the same name in every interactive shell. The npm
registry token, `GHE_NPM_TOKEN`, is one of them. To add or change one:

```sh
sops edit secrets/env.yaml   # Neovim without plugins, on tmpfs
rebuild && exec bash
```

Other kinds of secrets, how to use them in config files and services, and
troubleshooting are covered in `.agents/skills/sops-secrets/SKILL.md`, which
coding agents also load.

## Binary caches

Every machine pulls from the caches in `modules/binary-caches.nix`: numtide's
(Claude Code and pi) and our own public Cachix cache,
[nixos-rodat.cachix.org](https://nixos-rodat.cachix.org). NixOS hosts get them
from the config. Other distros need them in `/etc/nix/nix.conf`, which
`machine-setup` handles. Add new caches to that file only, and don't use
`cachix use`.

After every `rebuild`, run `cache-push`. It uploads the running NixOS system
(or, without NixOS, the current Home Manager generation) with everything it
needs, except what nixos-rodat or cache.nixos.org already has.
`cache-push ./result` pushes other builds. It authenticates with
`CACHIX_AUTH_TOKEN` from `secrets/env.yaml`.

CI (`.github/workflows/build.yml`) does the same on GitHub for every push to
main and every pull request. It builds each x86_64 configuration and package in
the flake's `checks`, skips any already in the cache, and pushes the rest. It needs the
repository secret `CACHIX_AUTH_TOKEN`. The cache is public: anyone with a
store path's hash can download it, including generated config files and Claude
Code.
