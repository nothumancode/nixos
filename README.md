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
hosts/wsl.nix           nixosConfigurations.rodat, NixOS-WSL: WSL and Zscaler
hosts/beelink/          nixosConfigurations.beelink, a NixOS desktop whose user is tomas
hosts/sandbox/          the sandbox image for Modal and Vercel; see Sandboxes below
modules/common.nix      NixOS hosts and the Macs: Nix, binary caches, nh and `rebuild`, fonts, the user's Home Manager config
modules/nixos.nix       every NixOS host: common.nix, the user, Docker, Nix daemon limits
modules/darwin.nix      the Macs (darwinConfigurations.studio and .mini), which differ only in name
modules/zscaler/        opt-in trust for the Zscaler root CA on NixOS (`zscaler.enable`)
modules/caches.nix      the binary caches every machine pulls from; see Binary caches below
modules/home/core.nix   the portable part: bash and zsh, git/gh, micro, Claude Code, pi, direnv, rg, fd, jq; no language runtimes
modules/home/machine.nix   every machine: core plus atuin and Doppler
modules/home/           one Home Manager module per feature (gh.nix, micro/, claude-code.nix, atuin.nix, doppler.nix), imported by core.nix or machine.nix
packages.nix            `nix run .#<name>`: the programs in pkgs/
pkgs/                   programs nixpkgs lags on (relate: upstream's release binary), each updated by its `update.sh`
templates/              flake templates for new projects; see Templates below
.agents/skills/         instructions for coding agents (also linked from .claude/skills/): config-notes, machine-setup, knowledge
.brain/                 what agents learned that the code doesn't show: a Relate knowledge graph as markdown notes; see AGENTS.md
.github/workflows/      CI: builds every configuration and pushes it to the binary cache, tests the templates
```

The config holds what every machine needs whatever the project: shells and
their history, git, the editor, the agents (Claude Code and pi), Doppler and
Nix. No language
runtime or package manager is on PATH: Python, Node.js, uv, Bun, Rust, a
database and the like come from a project's dev shell, which direnv loads when
you `cd` in; the [templates](#templates) set one up. The Home Manager build
fails if one of them reaches PATH (`modules/home/core.nix` lists the names).
For a tool you need once: `nix run nixpkgs#<tool>`.

Claude Code and pi come from
[llm-agents](https://github.com/numtide/llm-agents.nix), prebuilt in numtide's
cache. Sign in with `/login`; each keeps its config where it puts it
(`~/.claude`, `~/.pi`). The only settings of ours connect them to atuin (see
[Shell history](#shell-history)): a switch merges its hooks and MCP server
into `~/.claude/settings.json` without touching the rest, and adds two
extensions to `~/.pi/agent/extensions`. `nix run .#relate` runs
upstream's current [Relate](https://relatedb.ai) release, which agents use to
read and write `.brain`.

After the first switch, `rebuild` applies changes: `nh os switch` on NixOS,
`nh darwin switch` on the Macs. The checkout is expected at `~/nixos`. Once a
week `nh clean` deletes old generations (keeping the last 5 and the last 14 days'), collects
garbage and deduplicates the store; GC roots such as `result` links and
direnv's dev shells stay (`modules/common.nix`).

## Set up a machine

Ask an agent. In `~/nixos`, start `claude` or `pi` and say "set up this
machine". The `machine-setup` skill checks what's missing, does what it can, and
hands you one step at a time: installing the config, Zscaler, GitHub, Doppler,
atuin, Claude, pi, Docker, fonts. Ask the same when a login or service seems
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
login, sudo and your services work, run `nh os switch "$HOME/nixos#beelink"`.

## Editor

The editor is [micro](https://micro-editor.github.io) (`EDITOR` and `VISUAL`),
with the [mlsp](https://github.com/Andriamanitra/mlsp) plugin for language
servers and a format-on-save plugin of ours:

| Language | Completion and diagnostics | Formatted on save by |
| --- | --- | --- |
| Nix | nil | nixfmt |
| Python | ty | ruff |
| TypeScript, JavaScript | TypeScript 7 (`tsc --lsp`) | the project's Biome or Prettier |
| JSON | none | the project's Biome or Prettier |
| Bash | words in the file; shellcheck on save | shfmt |

Tab completes. A project's own Biome or Prettier (`node_modules/.bin`) wins
over one on PATH; without either, TypeScript isn't formatted. The formatters
come after the project's tools on micro's PATH, so a dev shell's ruff or
nixfmt is the one that runs.

In micro, Ctrl-E opens the command prompt: `format` formats now,
`set autofmt.onsave off` stops formatting on save (`setlocal` for one file),
and `lsp hover`, `lsp goto-definition`, `lsp find-references`, `lsp rename`
and `lsp diagnostic-info` ask the language server. Ctrl-Z undoes a format.

## Shell history

[atuin](https://atuin.sh) keeps the shell history of bash and zsh in a local
database and replaces Ctrl-R and the Up arrow with its search: Enter runs the
chosen command, Tab puts it on the prompt to edit. Search shows the commands
of both shells. A background daemon writes the history and keeps the search
index. `atuin import auto` brings in the history from before.

Claude Code and pi are wired in as `atuin setup` would do it: the commands
they run go into the same history, marked `claude-code` or `pi`; the daemon
keeps their sessions as threads (prompts, replies, tool calls and their
results, minus the secrets atuin recognises); and the `atuin` MCP server lets
them search both (pi calls it from `codemode` scripts). `atuin threads list`
and `atuin threads show latest` read the threads. Don't run `atuin setup`:
this config already does what it would, and the files it edits belong to
Home Manager or the agents.

Nothing leaves the machine until you sign in with `atuin register` or
`atuin login`; then atuin syncs the history and the threads between
machines, end-to-end encrypted. Sandboxes don't have atuin.

## Secrets

Doppler holds the secrets; nothing in this config holds or needs one, so
rebuilding needs no login. Sign in once per machine with `doppler login`, then
pick a project and config for a directory with `doppler setup`.
`doppler run -- <command>` runs a command with that config's secrets as
environment variables. For a command that needs just one, pass it alone:
`TOKEN="$(doppler secrets get TOKEN --plain)" my-command` (`-p` picks another
project, `-c` another config).

Other tools sign in by themselves: `/login` in Claude Code and pi,
`gh auth login` for GitHub.

## Binary caches

Every machine pulls from the caches in `modules/caches.nix`: numtide's
(Claude Code and pi), nixpkgs-python's (CPython for the uv template) and our own public Cachix cache,
[nixos-rodat.cachix.org](https://nixos-rodat.cachix.org), which the config puts
in the system's `nix.conf`. Add new caches to that file only, and don't use
`cachix use`.

CI (`.github/workflows/build.yml`) fills our cache on every push to main and
every pull request. It builds each configuration and package in the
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
core (bash and zsh, git and gh, micro without its language servers, Claude Code,
pi, direnv, Nix) for root, with Home Manager's files already linked, so a sandbox starts with nothing to
install or activate. Projects bring their own tools with `nix develop`. CI publishes the image on every push to main
(`.github/workflows/sandbox-image.yml`), tagged with the commit and `latest`.
Pin the commit tag for reproducible sandboxes.

- Modal: `modal.Image.from_registry("ghcr.io/nothumancode/sandbox:<commit>")`.
- Vercel: `Sandbox.create({ image: "vcr.vercel.com/<team>/<project>/sandbox:<commit>" })`,
  once the workflow's VCR variables are set.

Secrets come from the platform as environment variables (Modal Secrets,
Vercel `env`), and each is optional: `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN`
(Claude Code), `ANTHROPIC_API_KEY`, `OPENAI_API_KEY` or `OPENROUTER_API_KEY`
(pi), `GH_TOKEN` (gh and git). To try it locally:
`nix build .#sandbox-image && ./result | docker load`.
