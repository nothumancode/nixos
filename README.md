# nixos

NixOS, nix-darwin and Home Manager configuration for rodat. The same Home
Manager setup runs on NixOS hosts (including NixOS-WSL), on the Macs through
nix-darwin, and standalone on any other Linux distribution with Nix.

```
flake.nix               nixosConfigurations (NixOS), darwinConfigurations (Macs), homeConfigurations (other Linux)
hosts/wsl/              NixOS-WSL: WSL, Zscaler and the Windows Rex CLI
hosts/studio/, hosts/mini/   the Mac Studio and Mac mini (aarch64-darwin)
hosts/sandbox/          the sandbox image for Modal and Vercel; see Sandboxes below
modules/nixos/          shared by every NixOS host: Nix, user, Home Manager, nh, Docker, fonts
modules/darwin/         shared by every Mac: Nix, user, Home Manager, nh, zsh, fonts
modules/home/core.nix   the portable part: bash and zsh, git/gh, Neovim, tmux, Claude, pi, wit, CLI tools
modules/home/           every machine: core.nix plus secrets, cache-push, gcloud, Rex, cns
modules/home/standalone.nix   only for Linux without NixOS
modules/zscaler/        opt-in trust for the Zscaler root CA (`zscaler.enable`)
modules/binary-caches.nix   the binary caches every machine pulls from; see Binary caches below
pkgs/                   packages nixpkgs lacks or lags on (fnox: upstream's release binaries)
secrets/                sops files encrypted with GCP KMS (.sops.yaml); see Secrets below
.agents/skills/         instructions for coding agents (also linked from .claude/skills/)
.agents/ledger.md       what agents learned that the code doesn't show; see AGENTS.md
.github/workflows/      CI: builds every configuration and pushes it to the binary cache
```

After the first switch, `rebuild` applies changes: `nh os switch` on NixOS,
`nh darwin switch` on the Macs, `nh home switch` elsewhere. Then `cache-push` uploads the result to our binary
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

Edit `~/nixos/fnox.toml` to change fnox's global configuration. Home Manager
links `~/.config/fnox/config.toml` to that file; edits need no rebuild. Keep
plaintext secrets out of it: use encrypted values or provider references instead.
fnox itself is upstream's release binary, not nixpkgs' older build;
`pkgs/fnox/update.sh` moves it to the latest release, then `rebuild`.

## Binary caches

Every machine pulls from the caches in `modules/binary-caches.nix`: numtide's
(Claude Code and pi) and our own public Cachix cache,
[nixos-rodat.cachix.org](https://nixos-rodat.cachix.org). NixOS hosts and Macs
get them from the config. Other distros need them in `/etc/nix/nix.conf`, which
`machine-setup` handles. Add new caches to that file only, and don't use
`cachix use`.

After every `rebuild`, run `cache-push`. It uploads the running NixOS or
nix-darwin system (otherwise the current Home Manager generation) with everything it
needs, except what nixos-rodat or cache.nixos.org already has.
`cache-push ./result` pushes other builds. It authenticates with
`CACHIX_AUTH_TOKEN` from `secrets/env.yaml`.

CI (`.github/workflows/build.yml`) does the same on GitHub for every push to
main and every pull request. It builds each configuration in the flake's
`checks` on a runner of its system (Ubuntu for x86_64-linux, macOS for
aarch64-darwin), skips any already in the cache, and pushes the rest. It needs the
repository secret `CACHIX_AUTH_TOKEN`. The cache is public: anyone with a
store path's hash can download it, including generated config files and Claude
Code.

## Sandboxes

`hosts/sandbox` builds an image for Modal and Vercel sandboxes: the portable
core (bash and zsh, Neovim, tmux, Claude Code, pi, gh, Nix) for root, with
Home Manager's files already linked, so a sandbox starts with nothing to
install or activate. CI publishes it on every push to main
(`.github/workflows/sandbox-image.yml`), tagged with the commit and `latest`.
Pin the commit tag for reproducible sandboxes.

- Modal: `modal.Image.from_registry("ghcr.io/nothumancode/sandbox:<commit>")`.
- Vercel: `Sandbox.create({ image: "vcr.vercel.com/<team>/<project>/sandbox:<commit>" })`,
  once the workflow's VCR variables are set.

Secrets come from the platform as environment variables (Modal Secrets,
Vercel `env`), not sops, and each is optional: `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN`,
`OPENAI_API_KEY`, `OPENROUTER_API_KEY`, `RADIUS_API_KEY` (pi and its Radius MCP
server), `GH_TOKEN`. To try it locally:
`nix build .#sandbox-image && ./result | docker load`.
