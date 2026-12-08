# nixos

NixOS, nix-darwin and Home Manager configuration for rodat. The same Home
Manager setup runs on NixOS hosts (including NixOS-WSL), on the Macs through
nix-darwin, and standalone on any other Linux distribution with Nix.

## Layout

The flake follows the [dendritic pattern](https://github.com/mightyiam/dendritic):
every `.nix` file under `hosts/` and `modules/` is a
[flake-parts](https://flake.parts) module, imported automatically by
[import-tree](https://github.com/denful/import-tree). Paths with a part starting
with `_` are skipped; those are plain Nix, such as data. A file holds one feature
and configures it for every kind of machine it applies to, as
`flake.modules.<class>.<name>` (classes `nixos`, `darwin`, `homeManager`). Several
files can add to the same name, and their parts merge. Hosts pick modules by
name. Modules get flake inputs from the file they're in, not from `specialArgs`.

```
flake.nix               inputs; outputs are everything under hosts/ and modules/
hosts/wsl/              nixosConfigurations.rodat, NixOS-WSL: WSL, Zscaler and the Windows Rex CLI
hosts/beelink/          nixosConfigurations.beelink, a NixOS desktop whose user is tomas
hosts/studio/, hosts/mini/   darwinConfigurations: the Mac Studio and Mac mini (aarch64-darwin)
hosts/linux/            homeConfigurations for Linux without NixOS
hosts/sandbox/          the sandbox image for Modal and Vercel; see Sandboxes below
modules/base.nix        nixos.base and darwin.base, the profiles every NixOS host and Mac starts from
modules/user.nix        the user (`user`, rodat unless the host sets it), with Home Manager (homeManager.machine) on NixOS and the Macs
modules/nix.nix, nh.nix, fonts.nix   Nix itself, nh and `rebuild`, fonts: on NixOS, the Macs and other Linux
modules/docker.nix      Docker Engine on NixOS
modules/1password.nix   the 1Password CLI, op: Windows' op.exe on WSL, nixpkgs' elsewhere
modules/zscaler/        opt-in trust for the Zscaler root CA (`zscaler.enable`), system and Home Manager
modules/binary-caches/  the binary caches every machine pulls from; see Binary caches below
modules/home/core.nix   homeManager.core, the portable part: bash and zsh, git/gh, Neovim, tmux, Claude, Codex, pi, wit, fnox, dotenvx, relate, CLI tools
modules/home/machine.nix   homeManager.machine, every machine: core plus secrets, Doppler CLI, mise, cache-push, gcloud, Rex, cns
modules/home/standalone.nix   homeManager.standalone, only for Linux without NixOS
modules/home/           one Home Manager feature per file (homeManager.tmux, .neovim, .pi, ...)
modules/flake/          the flake's systems, formatter, checks and templates
templates/              flake templates for new projects and new features; see Templates below
pkgs/                   packages nixpkgs lacks or lags on (fnox, relate: upstream's release binaries; dotenvx: upstream's, built with our features and mirrored to a release here; mcpfs: built from source), each also `nix run .#<name>` and updated by its `update.sh`
fnox.toml               global fnox config and encrypted secrets; see Secrets below
.agents/skills/         instructions for coding agents (also linked from .claude/skills/)
.brain/                 what agents learned that the code doesn't show: a Relate knowledge graph as markdown notes; see AGENTS.md
.github/workflows/      CI: builds every configuration and pushes it to the binary cache, tests the templates
```

The Home Manager modules are also outputs of the flake, so another flake can
use one on its own: `imports = [ inputs.nixos.modules.homeManager.tmux ];`.
Most work anywhere. `machine` and the modules in it need this repo's secrets and
logins. Import each module once, because `core` already includes its features.

To add a [Relate guide](https://relatedb.ai/skills/) to an agent, call
`inputs.nixos.lib.relateSkill pkgs "<skill-name>"`. It returns a directory
containing `SKILL.md` and its references. For example, in Home Manager:

```nix
programs.codex.skills.relate-migrate-from-vector-search =
  inputs.nixos.lib.relateSkill pkgs "relate-migrate-from-vector-search";
```

| Skill | Use it for |
| --- | --- |
| `relate-agent-memory` | Long-term memory with provenance and two time axes |
| `relate-graphrag` | Fusing vector and full-text retrieval by reciprocal rank, followed by a graph hop |
| `relate-schema-design` | Labels, relationships, constraints, indexes and schema discovery |
| `relate-query-tuning` | Reading EXPLAIN/PROFILE plans and fixing index and traversal issues |
| `relate-migrate-from-vector-search` | Moving records and embeddings and verifying nothing was lost |

The [CLI bundle](https://relatedb.ai/docs/guides/agents/install-the-skill/#install-a-task-skill)
is one skill named `relate`; it does not contain the five task guides.
`relateSkill pkgs "relate"` takes that bundle from the packaged binary. The
five guides come from the website, pinned in `pkgs/relate/skills.json`.

`homeManager.relate` installs the CLI and gives each enabled harness (Claude
Code, Codex and pi) the same skills: the bundle, agent memory, GraphRAG, schema
design and query tuning. Migration stays opt-in. The standalone harness modules
and their `nix run` packages do not install Relate or any Relate skills.

To use mise alone, add this repo as a flake input named `nixos`, then choose
one import:

- **Home Manager:** `imports = [ inputs.nixos.homeManagerModules.mise ];` in the user's configuration.
- **Dendritic flake-parts:** `imports = [ inputs.nixos.flakeModules.mise ];` in a flake-parts module.
  This registers `config.flake.modules.homeManager.mise`; include that in the desired Home Manager profile.

On machines, Home Manager runs the native mise installers
([bash](https://mise.run/bash), [zsh](https://mise.run/zsh)) when the binary or
a shell's hook is missing. The first activation needs network access. The
installers write `~/.local/bin/mise` and a writable `.bashrc` and `.zshrc` under
`$XDG_STATE_HOME/mise-installer` (normally `~/.local/state/mise-installer`).
The managed `~/.bashrc` and `~/.zshrc` source them; opening a shell never runs
the installer.

Claude Code, Codex, pi, Neovim and tmux also run with this config without installing
anything, here or on any machine with Nix:

```sh
nix run .#claude -- <args>    # elsewhere: nix run github:nothumancode/nixos#claude -- <args>
nix run .#codex -- <args>     # elsewhere: nix run github:nothumancode/nixos#codex -- <args>
nix run .#pi -- <args>        # elsewhere: nix run github:nothumancode/nixos#pi -- <args>
nix run .#neovim -- <file>    # elsewhere: nix run github:nothumancode/nixos#neovim -- <file>
nix run .#tmux -- <args>      # elsewhere: nix run github:nothumancode/nixos#tmux -- <args>
```

They leave your own config alone. Claude Code and pi keep their directories in
`~/.local/state/nix-run/claude` and `~/.local/state/nix-run/pi`, so sign in
again there (`/login`, or the providers' API keys). Codex likewise keeps its login
and sessions in `~/.local/state/nix-run/codex`, separate from `~/.codex`. Neovim skips
`~/.config/nvim`. tmux runs its own server (`tmux -L nix-run`) and saves
sessions in `~/.local/state/nix-run/tmux`. `modules/flake/home-packages.nix`
turns a Home Manager module into such a package, says which modules have none
and why, and CI caches each one.

After the first switch, `rebuild` applies changes: `nh os switch` on NixOS,
`nh darwin switch` on the Macs, `nh home switch` elsewhere. Then `cache-push` uploads the result to our binary
cache. The checkout is expected at `~/nixos`. Once a week `nh clean` deletes
old generations (keeping the last 5 and the last 14 days'), collects garbage and
deduplicates the store; GC roots such as `result` links and direnv's dev shells
stay (`modules/nh.nix`).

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

## Binary caches

Every machine pulls from the caches in `modules/binary-caches/_caches.nix`: numtide's
(Claude Code and pi), nixpkgs-python's (CPython for the uv template) and our own public Cachix cache,
[nixos-rodat.cachix.org](https://nixos-rodat.cachix.org). NixOS hosts and Macs
get them from the config. Other distros need them in `/etc/nix/nix.conf`, which
`machine-setup` handles. Add new caches to that file only, and don't use
`cachix use`.

After every `rebuild`, run `cache-push`. It uploads the running NixOS or
nix-darwin system (otherwise the current Home Manager generation) with everything it
needs, except what nixos-rodat or cache.nixos.org already has.
`cache-push ./result` pushes other builds. It authenticates with
`CACHIX_AUTH_TOKEN` from the environment or, if unset, from the global fnox config.

CI (`.github/workflows/build.yml`) does the same on GitHub for every push to
main and every pull request. It builds each configuration in the flake's
`checks` on a runner of its system (Ubuntu for x86_64-linux, macOS for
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
| `module` | a new feature of this flake (or another dendritic one): NixOS, nix-darwin and optional Home Manager parts in one file |
| `uv` | Python with uv, on the CPython version in `.python-version` from [nixpkgs-python](https://github.com/cachix/nixpkgs-python), built by uv2nix |
| `bun` | TypeScript on Bun, built by bun2nix |
| `rust` | Rust with the toolchain in `rust-toolchain.toml` (rust-overlay), built by crane |

Every template but `module` has an `AGENTS.md` (`CLAUDE.md` links to it). It
tells coding agents to get every tool, toolchain and script through Nix, pure
where they can. Agents choose the tools, and pure or impure, without asking
the user. The part before "This project" is the same in each, and the check
`templates-agents-md` fails if they drift apart. The uv template needs
nixpkgs-python's binary cache, which machines on this config already use;
elsewhere, its `flake.nix` says what to add to `nix.conf`.

For `module`, copy `example.nix` under `modules/` with the feature's name
instead of using `nix flake init`, which would put it at the top of the repo.
`.github/workflows/templates.yml` creates a project from every template, runs
`nix flake check` and each dev shell on Ubuntu and macOS, and evaluates every
host with the module template enabled. It runs when the templates change and
weekly, because a new project locks the latest inputs.

## Sandboxes

`hosts/sandbox` builds an image for Modal and Vercel sandboxes: the portable
core (bash and zsh, Neovim, tmux, Claude Code, Codex, pi, gh, fnox, Nix) for root, with
Home Manager's files already linked, so a sandbox starts with nothing to
install or activate. Bun and devenv are installed lazily
(`modules/home/_lazy.nix`): the image has a small command that fetches the
program from the binary caches on first use. CI publishes the image on every push to main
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
