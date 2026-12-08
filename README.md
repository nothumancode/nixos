# nixos

NixOS, nix-darwin and Home Manager configuration for rodat. One Home Manager
setup runs inside NixOS (including NixOS-WSL) and inside nix-darwin on the
Macs.

## Layout

A plain flake: `flake.nix` lists every machine and every output, and each
module is imported by name. There is no flake-parts and no automatic import.
The `.nix` files carry no comments: the reasons behind their settings are in
[config-notes](.agents/skills/config-notes/SKILL.md), one section per file,
which coding agents read before changing a file and answer from when asked.

```
flake.nix               inputs, the machines, packages, checks, templates
hosts/wsl.nix           nixosConfigurations.rodat, NixOS-WSL: WSL, Zscaler and the Windows Rex CLI
hosts/beelink/          nixosConfigurations.beelink, a NixOS desktop whose user is tomas
hosts/sandbox/          the sandbox image for Modal and Vercel; see Sandboxes below
modules/common.nix      NixOS hosts and the Macs: Nix, binary caches, nh and `rebuild`, fonts, the user's Home Manager config
modules/nixos.nix       every NixOS host: common.nix, the user, Docker, Nix daemon limits
modules/darwin.nix      the Macs (darwinConfigurations.studio and .mini), which differ only in name
modules/zscaler/        opt-in trust for the Zscaler root CA on NixOS (`zscaler.enable`)
modules/caches.nix      the binary caches every machine pulls from; see Binary caches below
modules/home/core.nix   the portable part: bash and zsh, git/gh, Neovim, Claude Code, Codex, pi, wit, fnox, relate, direnv, CLI tools
modules/home/machine.nix   every machine: core plus secrets, cache-push, gcloud, Doppler, mise, Rex, cns
modules/home/           one Home Manager module per feature (claude.nix, pi.nix, neovim/, ...), imported by core.nix or machine.nix
packages.nix            `nix run .#<name>`: the agents with this config, fnox and relate
pkgs/                   programs nixpkgs lags on (fnox, relate: upstream's release binaries), each updated by its `update.sh`
templates/              flake templates for new projects; see Templates below
fnox.toml               global fnox config and encrypted secrets; see Secrets below
.agents/skills/         instructions for coding agents (also linked from .claude/skills/): config-notes, machine-setup, knowledge
.brain/                 what agents learned that the code doesn't show: a Relate knowledge graph as markdown notes; see AGENTS.md
.github/workflows/      CI: builds every configuration and pushes it to the binary cache, tests the templates
```

The config holds what every machine needs whatever the project: shells, git,
the editor, the agents, secrets and Nix. A project's own toolchain and tools
(Bun, Rust, devenv, dotenvx, ...) come from its dev shell, which direnv loads
when you `cd` in; the [templates](#templates) set one up. For a tool you need
once: `nix run nixpkgs#<tool>`.

`modules/home/relate.nix` installs the [Relate](https://relatedb.ai) CLI and
gives Claude Code, Codex and pi its skills: the one bundled in the binary and
four [task guides](https://relatedb.ai/skills/) (agent memory, GraphRAG, schema
design, query tuning), pinned in `pkgs/relate/skills.json`.

mise is installed by upstream's native installers
([bash](https://mise.run/bash), [zsh](https://mise.run/zsh)), which Home Manager
runs when the binary or a shell's hook is missing. The first activation needs
network access. They write `~/.local/bin/mise` and a writable `.bashrc` and
`.zshrc` under `$XDG_STATE_HOME/mise-installer` (normally
`~/.local/state/mise-installer`). The managed `~/.bashrc` and `~/.zshrc` source
them; opening a shell never runs the installer. Another flake's Home Manager
can use the module alone: `imports = [ inputs.nixos.homeManagerModules.mise ];`
with this repo as the input `nixos`.

Claude Code, Codex and pi also run with this config without installing
anything, here or on any machine with Nix:

```sh
nix run .#claude -- <args>    # elsewhere: nix run github:nothumancode/nixos#claude -- <args>
nix run .#codex -- <args>     # elsewhere: nix run github:nothumancode/nixos#codex -- <args>
nix run .#pi -- <args>        # elsewhere: nix run github:nothumancode/nixos#pi -- <args>
```

They leave your own config alone: each keeps its directory in
`~/.local/state/nix-run/<name>`, apart from `~/.claude`, `~/.codex` and
`~/.pi/agent`, so sign in again there (`/login`, or the providers' API keys).
`nix run .#fnox` and `nix run .#relate` run upstream's current releases.
`packages.nix` defines them all, and CI caches each one.

After the first switch, `rebuild` applies changes: `nh os switch` on NixOS,
`nh darwin switch` on the Macs. Then `cache-push` uploads the result to our
binary cache. The checkout is expected at `~/nixos`. Once a week `nh clean`
deletes old generations (keeping the last 5 and the last 14 days'), collects
garbage and deduplicates the store; GC roots such as `result` links and
direnv's dev shells stay (`modules/common.nix`).

## Set up a machine

Ask an agent. In `~/nixos`, start `claude` or `pi` and say "set up this
machine". The `machine-setup` skill checks what's missing, does what it can, and
hands you one step at a time: installing the config, Zscaler, GitHub, gcloud,
secrets, Claude, pi, Docker, fonts. Ask the same when a login or service seems
broken.

A new machine has neither the repo nor an agent yet. Either ask an agent on a
machine that has them ("walk me through setting up a new NixOS-WSL machine"), or
follow Bootstrap in [the skill](.agents/skills/machine-setup/SKILL.md#bootstrap).

### First switch on the Beelink

The Beelink still runs its previous configuration from `~/.config/nixos`.
`hosts/beelink` keeps its user, `tomas` (UID 1000, `/home/tomas`), as it is,
and its second account, `rodat` (UID 1001), without Home Manager.
Its hostname is `nixos`, like NixOS-WSL's, so name
the configuration: `#beelink`.

Build without activating: `nh os build "$HOME/nixos#beelink"`. `nh os test` is
no dry run: it leaves the boot default unchanged, but applies Home Manager to
`/home/tomas` at once, and Home Manager moves the dotfiles it replaces to
`*.hm-backup`. Back up important dotfiles and review what the old configuration
has that this one doesn't (its Home Manager desktop, SOPS secrets) first. Once
login, sudo and your services work, run `nh os switch "$HOME/nixos#beelink"`
and `cache-push`.

## Python scripts in Neovim

For a `.py` file with a `# /// script` metadata block (PEP 723), Neovim asks
uv for that script’s interpreter. Completion, go-to-definition and import
diagnostics use its dependencies, independently of other files in the project.
Opening a script does not install packages or run the script. For a new script,
or after changing its dependencies, save it and press `Space c s` in Normal
mode if you trust the dependencies. Pause after `Space c` to see **Sync uv
script dependencies** in the code menu. The shortcut runs `:UvScriptSync`,
which calls `uv sync --script` and refreshes basedpyright.
Ordinary Python files keep their usual project environment.

## Secrets

Machines use fnox with GCP KMS or age. No credentials are needed to rebuild:
decryption happens when a tool needs a secret. To set a value without putting
it in shell history, run `fnox set NAME` from `~/nixos` and enter it at the
hidden prompt. For a secret not exported by fnox, pass it only to the command
that needs it, e.g. `GHE_NPM_TOKEN="$(fnox get GHE_NPM_TOKEN)" npm install`.

Edit `~/nixos/fnox.toml` to change fnox's global configuration. Home Manager
links `~/.config/fnox/config.toml` to that file; edits need no rebuild. Keep
plaintext secrets out of it: use encrypted values or provider references instead.
fnox itself is upstream's release binary, not nixpkgs' older build;
`pkgs/fnox/update.sh` moves it to the latest release, then `rebuild`.

On machines with Doppler, `dg KEY` prints one secret in plain text.
It uses Doppler’s usual scope; override the project with `-p` or the config
with `-c`. For example: `TOKEN="$(dg TOKEN -c dev)" my-command`.

`pi` and `claude` launch directly and inherit the calling shell’s environment.
`claude-channel webhook [claude options]` starts Claude with the MCP server
`webhook` loaded as a development channel
(`--dangerously-load-development-channels server:webhook`).

## Binary caches

Every machine pulls from the caches in `modules/caches.nix`: numtide's
(Claude Code and pi), nixpkgs-python's (CPython for the uv template) and our own public Cachix cache,
[nixos-rodat.cachix.org](https://nixos-rodat.cachix.org), which the config puts
in the system's `nix.conf`. Add new caches to that file only, and don't use
`cachix use`.

After every `rebuild`, run `cache-push`. It uploads the running NixOS or
nix-darwin system with everything it needs, except what nixos-rodat or
cache.nixos.org already has.
`cache-push ./result` pushes other builds. It authenticates with
`CACHIX_AUTH_TOKEN` from the environment or, if unset, from the global fnox config.

CI (`.github/workflows/build.yml`) does the same on GitHub for every push to
main and every pull request. It builds each configuration and package in the
flake's `checks` on a runner of its system (Ubuntu for x86_64-linux, macOS for
aarch64-darwin), skips any already in the cache, and pushes the rest. It needs the
repository secret `CACHIX_AUTH_TOKEN`. The cache is public: anyone with a
store path's hash can download it, including generated config files and Claude
Code.

## Templates

`templates/` holds starting points for new flakes. Each comes with a dev shell,
`nix fmt` and `nix flake check`, so people and agents start from the same
setup:

```sh
nix flake init -t github:nothumancode/nixos#<name>       # into the current directory
nix flake new <dir> -t github:nothumancode/nixos#<name>  # into a new one
```

| Name | For |
| --- | --- |
| `generic` (the default) | anything: plain nixpkgs, empty outputs, no flake-parts |
| `dev-env` | a dev shell for a project whose own tools build it, with its commands as Nix packages |
| `uv` | Python with uv, on the CPython version in `.python-version` from [nixpkgs-python](https://github.com/cachix/nixpkgs-python), built by uv2nix |
| `bun` | TypeScript on Bun, built by bun2nix |
| `rust` | Rust with the toolchain in `rust-toolchain.toml` (rust-overlay), built by crane |

Every template has an `AGENTS.md` (`CLAUDE.md` links to it). It
tells coding agents to get every tool, toolchain and script through Nix, pure
where they can. Agents choose the tools, and pure or impure, without asking
the user. The part before "This project" is the same in each, and the check
`templates-agents-md` fails if they drift apart. The uv template needs
nixpkgs-python's binary cache, which machines on this config already use;
elsewhere, its `flake.nix` says what to add to `nix.conf`.

`.github/workflows/templates.yml` creates a project from every template and runs
`nix flake check` and each dev shell on Ubuntu and macOS. It runs when the
templates change and weekly, because a new project locks the latest inputs.

## Sandboxes

`hosts/sandbox` builds an image for Modal and Vercel sandboxes: the portable
core (bash and zsh, Neovim, Claude Code, Codex, pi, gh, fnox, Nix) for root, with
Home Manager's files already linked, so a sandbox starts with nothing to
install or activate. Projects bring their own tools with `nix develop`. CI publishes the image on every push to main
(`.github/workflows/sandbox-image.yml`), tagged with the commit and `latest`.
Pin the commit tag for reproducible sandboxes.

- Modal: `modal.Image.from_registry("ghcr.io/nothumancode/sandbox:<commit>")`.
- Vercel: `Sandbox.create({ image: "vcr.vercel.com/<team>/<project>/sandbox:<commit>" })`,
  once the workflow's VCR variables are set.

Secrets come from the platform as environment variables (Modal Secrets,
Vercel `env`), and each is optional: `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN`,
`OPENAI_API_KEY`, `OPENROUTER_API_KEY`, `RADIUS_API_KEY` (pi and its Radius MCP
server), `GH_TOKEN`, `FNOX_AGE_KEY` (fnox, for a project's age-encrypted
`fnox.toml`). To try it locally:
`nix build .#sandbox-image && ./result | docker load`.
