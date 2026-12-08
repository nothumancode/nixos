---
name: config-notes
description: Why each part of this NixOS, nix-darwin and Home Manager config is the way it is. The .nix files carry no comments, so the reasons, constraints and traps behind their settings are here, under each file's path. Use before changing any .nix file in this repo (read that file's section first), when asked why something is set the way it is or what would break if it changed, and after a change, to keep the file's notes true.
---

# Config notes

The `.nix` files here have no comments: names, option descriptions and
assertions say what the code does. This file says why, one section per file.
`README.md` has the layout and daily use, `AGENTS.md` the rules for a change,
and `.brain` (the `knowledge` skill) the history: what failed, what was
decided and what is open.

## Keeping this file true

- Read a file's section before changing the file: `grep -n '^## \|^### '`
  lists them.
- Change the note with the code. Delete the note when its code goes. A new
  setting gets a note only when a reader couldn't tell why it is there; first
  try a better name, a `let` binding, an option with a `description`, or
  `lib.assertMsg`.
- Don't put the note back as a comment. Comments inside generated files
  (shell scripts, Lua, the `#USAGE` lines of `dg`) are part of the program
  and stay.
- Two files keep their generated headers: `hosts/beelink/hardware.nix`
  (nixos-generate-config) and `templates/bun/bun.nix` (bun2nix).

## How modules depend on each other

- `inputs` is the only argument beyond the module system's own. `flake.nix`
  passes it as `specialArgs` (system modules) and `modules/common.nix` as
  `extraSpecialArgs` (Home Manager).
- A host's user and configuration name are options, `host.user` and
  `host.configName`, declared in `modules/common.nix`. `flake.nix` sets
  `host.configName` from the attribute name; a host that isn't rodat's sets
  `host.user` in its own file (`hosts/beelink`).
- A module that sets or reads another module's options imports that module.
  The module system loads a path once however often it is imported, so the
  repeated `imports` cost nothing and each file evaluates on its own:
  `relate.nix` imports the three agents, `rex.nix` imports `claude.nix`,
  `cachix.nix` imports `fnox.nix`, `agent-telemetry` imports `claude.nix`,
  `pi.nix` and `fnox.nix`, and a host that configures Rex or cns for its user
  imports `rex.nix` or `cns.nix` there.
- `packages.nix` evaluates `claude.nix`, `codex.nix` and `pi.nix` each on its
  own, so those three must keep evaluating without `core.nix` around them.

## flake.nix

- `capnshell` has no `inputs.nixpkgs.follows`: its Bun packaging depends on
  the nixpkgs it pins. Every other input follows ours.
- `agent-skills` is not a flake (`flake = false`); it is a tree of skills.
- The hostname of the WSL machine is `nixos`, its configuration `rodat`.
  That is why `host.configName` exists: nh would look for a configuration
  named after the hostname.
- The Macs have no file under `hosts/`: they differ in nothing but the name.
- `homeConfigurations.sandbox` is not a machine. It is the Home Manager
  config the sandbox image is built from.
- `pkgsBySystem` allows unfree packages for Claude Code.
- `checks` are generated from the configurations and packages, and CI builds
  whatever its runner's system has, so a new host or package is cached
  without editing CI. `sandbox-image` is left out: its own workflow
  publishes it.
- The formatter skips `templates/bun/bun.nix`: bun2nix rewrites it on every
  `bun install` without the final newline nixfmt adds.
- `homeManagerModules.mise` lets another flake use the mise installer alone
  (`imports = [ inputs.nixos.homeManagerModules.mise ];`). Nix warns
  "unknown flake output 'homeManagerModules'"; the name is the convention
  Home Manager modules use, and the warning is harmless.

## packages.nix

- `nix run .#<name>` installs and activates nothing and leaves the user's own
  config alone. CI caches each package, so it mostly downloads.
- `evalHomeModule` evaluates one Home Manager module for a placeholder user
  (`nix-run`, home `/var/empty`). The packages take the program and the files
  Home Manager would link into `$HOME`.
- `homeFilesUnder` copies the links, not their targets, so a package keeps
  only what the links point to. The directory names (`.claude`, `.codex`,
  `.pi/agent`) are where each Home Manager module puts its files. If upstream
  moves one, the package's build fails at `cp`, and so does its CI check.
- `agentWithOwnConfigDir`: each agent keeps
  `~/.local/state/nix-run/<name>`, apart from `~/.claude`, `~/.codex` and
  `~/.pi/agent`, so the user signs in again there. On every start the store
  links from the last start are deleted before the new ones are linked, so a
  file this version dropped goes too. What the agent wrote (login, sessions)
  stays.
- `fnox` and `relate` are upstream's release binaries with no config of ours.

## modules/caches.nix

- The only list of binary caches, as URL = public key. `modules/common.nix`
  applies it, `hosts/sandbox/image.nix` writes it into the image, and CI and
  the machine-setup doctor read it with `nix eval -f` before anything is
  built. `cachix use` edits configuration this flake doesn't read.
- `cache.numtide.com`: prebuilt Claude Code, Codex and pi (the `llm-agents`
  input).
- `nixpkgs-python.cachix.org`: every CPython release, for projects from the
  `uv` template. Without it Nix compiles Python.
- `nixos-rodat.cachix.org`: ours, what `cache-push` and CI upload.

## modules/common.nix

- `warn-dirty = false`: agents edit `~/nixos` all the time, and every nix
  command there would warn.
- nh builds as the user and uses sudo only to activate, which a user-owned
  git checkout needs. `programs.nh.flake` names the configuration
  (`#${configName}`) because nh would otherwise look for the hostname.
- `nh clean` runs weekly: keeps the last 5 generations and those of the last
  14 days, collects garbage and hard-links identical files. `--no-gcroots`
  leaves result links and direnv's dev shells alone, so nothing in use goes.
- Geist Mono Nerd Font matches the Neovim theme. On NixOS it serves Linux GUI
  apps, WSLg included; a Windows terminal needs the font installed on
  Windows.
- `backupFileExtension`: Home Manager moves aside a file it would replace
  instead of failing, such as `~/.pi/agent/settings.json` written by an
  agent before the first switch.

## modules/nixos.nix

- The `docker` group gives Docker without sudo, which is root-equivalent.
- No vim in `systemPackages`: every user has Neovim, and root keeps nano.
- `documentation.nixos.enable = false`: the manual and `configuration.nix(5)`
  are rendered from every option of every module, which cost evaluation time
  and memory on each switch. Options are on search.nixos.org (`nh search`)
  and in Neovim through nixd.
- nix-daemon memory limits: builds run inside `nix-daemon.service`. Past
  `MemoryHigh` the kernel throttles builds and reclaims their memory; at
  `MemoryMax` it kills one build instead of the system thrashing.
  Percentages are of the machine's RAM (on WSL, the VM's). Evaluation runs
  as the user under nh and isn't counted. How many builds run at once is per
  host.
- `daemonCPUSchedPolicy = "batch"`: builders give way to interactive
  programs.
- Docker Engine runs as a systemd service with the CLI, buildx and compose.
  dockerd trusts the system CA bundle, so pulls work behind Zscaler; a build
  that downloads inside a container still needs the root CA in the image.

## modules/darwin.nix

- nix-darwin manages the daemon and `/etc/nix/nix.conf`, so the Macs run the
  Nix from the official installer, not Determinate Nix.
- zsh is the login shell. nix-darwin's `/etc/zshrc` puts Nix on PATH; Home
  Manager writes `~/.zshrc`.
- `system.stateVersion` stays at the value of the first install.
- Neither Mac has been built or switched from this layout; they only
  evaluate.

## modules/zscaler/default.nix

Zscaler intercepts TLS on the work network and re-signs it with its own root
CA. The Macs aren't behind it.

- `nix.settings.ssl-cert-file` and the daemon's `NIX_SSL_CERT_FILE`:
  fetchers (`fetchurl`, `fetchgit`) run in the build sandbox with nixpkgs'
  own CA bundle, which lacks the Zscaler root, so uncached sources failed
  TLS. Nix mounts `ssl-cert-file` in fixed-output sandboxes and passes the
  daemon's variable through.
- The session variables are for tools that ignore the system store. Tested
  on rodat on 2026-12-08, each tool with and without its variable:
  - `SSL_CERT_FILE`: httpx, and so the OpenAI and Anthropic Python SDKs,
    failed without it. OpenSSL, Python's `ssl`, Go and rustls-native-certs
    read it too.
  - `REQUESTS_CA_BUNDLE`: `requests` from PyPI uses certifi's own roots and
    ignores `SSL_CERT_FILE`. botocore reads this variable too.
  - `NODE_EXTRA_CA_CERTS`: Node and Bun binaries not built by nixpkgs
    (Claude Code, pi's runtime, a Node from mise). nixpkgs' node, bun and
    deno read the system store and work without it.
  - `UV_SYSTEM_CERTS`: uv 0.13 from nixpkgs works without it; it stays for a
    uv from elsewhere.
  - `CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE`: gcloud bundles its own roots.
- Already fine with no variable: curl, wget, git, gh, npm, pip, Python's
  urllib and grpcio. A tool that still fails TLS here most likely bundles
  its roots: look for its own CA variable, add it to this list and to the
  test above. A program whose roots are compiled in (rustls with
  webpki-roots) can't be fixed from here, nor can HTTPS inside a container.
- systemd user services don't reliably get session variables. A service
  that makes TLS connections with Node or Bun needs the variable itself;
  `hosts/wsl.nix` gives cns the session's value.
- SSH is unreliable through the proxy, which is why git uses HTTPS
  (`modules/home/gh.nix`).

## hosts/wsl.nix

NixOS-WSL options: https://github.com/nix-community/NixOS-WSL

- `max-jobs = 4`, `cores = 4`: the VM has 16 threads and 11 GiB of RAM. With
  Nix's defaults 16 builds of 16 compiler processes each ran at once, and a
  rebuild that compiled fnox from source froze the machine.
- `programs.rex.windowsCli`: the `rex` command here is the Windows client,
  so it controls panes in the Windows app, not the Linux server below.
- `services.rex`: this distro runs its own Rex server as a systemd user
  service, separate from Windows'. `127.0.0.1:7298` is for
  `cns forward lf-nixos 7298` from the Mac Studio, whose Tailscale serve
  publishes it on the tailnet. Anyone who reaches that address gets a shell
  as rodat, so it stays on loopback and cns grants decide who reaches it.
- Ports: WSL2 distros share one network stack. 7298 must be free in all of
  them, and cns uses 47382 because the Mise distro's cns daemon listens on
  the default, 47381. Each daemon has its own identity and dials out to its
  relay, so the port only has to differ.
- `services.cns.environment`: see `modules/zscaler`.
- Docker Engine runs in this distro with no WSL workarounds. Published ports
  reach Windows on localhost. Docker Desktop on Windows is a separate
  engine and doesn't support its WSL integration in a distro with its own:
  keep NixOS unticked in Settings > Resources > WSL integration, and keep
  the default-distro integration off if NixOS becomes the default. The two
  engines can't publish the same port.
- `system.stateVersion` is the release first installed; never change it.

## hosts/beelink

A NixOS desktop that has never been switched to this config. `hardware.nix`
is the machine's `/etc/nixos/hardware-configuration.nix`; the rest comes from
its previous configuration (`~/.config/nixos` there), without SOPS, whose
secrets move to fnox.

- `tomas` has UID 1000 and `/home/tomas` already; NixOS keeps both. Linger
  keeps the Rex server up with no one logged in. The `tss` group is for
  Setec, which uses the kernel TPM resource manager (`/dev/tpmrm0`).
- `rodat` is a second account from the previous configuration (UID 1001),
  with no Home Manager and no sudo.
- `rex-http` bridges Rex's socket to plain HTTP on the LAN
  (`192.168.1.66:7297`), which the WSL work computer also forwards a port
  to. Rex sees every caller as tomas, so whoever reaches the port gets a
  shell: socat accepts `192.168.1.0/24` only, and the firewall opens the
  port on the LAN interfaces only, never `tailscale0`. It is a bridge, not
  `services.rex.extraListen`, so turning it on or off never restarts Rex and
  its sessions.
- Sleep and hibernate are off so the machine stays reachable.
- GNOME Keyring provides the Secret Service; gpg-agent stays the SSH agent.
- Hyprland is optional: the default target is a text login.
- `max-jobs = 1`: 13 GiB of RAM.

## hosts/sandbox/home.nix

- `core.nix` only, as root. Secrets come from the platform as environment
  variables (Modal Secrets, Vercel environment variables):
  `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` for Claude Code;
  `OPENAI_API_KEY`, `OPENROUTER_API_KEY` and `RADIUS_API_KEY` for pi (the
  last also signs in to the Radius MCP server); `GH_TOKEN` for gh and git;
  `FNOX_AGE_KEY` for fnox. Each is optional: the config reads none of them,
  so a missing one only leaves that tool signed out.
- `languageTools = false`: about 300 MB. Agents in a sandbox use the
  project's own tools, and a smaller image starts sooner.
- `IS_SANDBOX=1` lets Claude Code skip permission prompts as root
  (`--dangerously-skip-permissions`), which it allows only in sandboxes.

## hosts/sandbox/image.nix

- The image is the Home Manager generation already applied: every file of
  `home-files` is linked into `/root` as `home-manager switch` would link it,
  and `~/.nix-profile` points at the generation's packages. The rest of
  activation (systemd, onChange hooks) has nothing to do in a fresh
  container. That is why `mise.nix`, which installs at activation, is not in
  `core.nix`. Sandboxes aren't switched; a new image replaces them.
- `etcFiles`: root's home is `/root` (`dockerTools.fakeNss` uses
  `/var/empty`). `/etc/home-manager-generation` refers to the generation so
  the Nix database registers its whole closure; `includeNixDB` only registers
  the closure of `contents`.
- Nix is single-user as root with this repo's caches. `nixpkgs` in flake
  references and `NIX_PATH` is the image's own nixpkgs, pinned and already in
  the image. There is no global flake registry, so other flakes need full
  references (`github:owner/repo`).
- Builds are sandboxed (tested on Vercel); where the kernel can't, Nix falls
  back to unsandboxed builds. If builds fail under Modal's gVisor, run with
  `NIX_CONFIG='sandbox = false'`.
- `sessionVariablesAsEnv`: the variables Home Manager sets in login shells,
  for commands a platform runs without one. Nothing expands them in the
  image's `Env`, so the assertion refuses a value that refers to another
  variable.
- `baseUserland`: Home Manager's packages assume the OS provides these.
- `/usr/local/bin` links to the profile for platforms that don't pass on the
  image's environment. `bash -l -c` adds the session variables.
- Test: `nix build .#sandbox-image && ./result | docker load`, then
  `docker run --rm -it sandbox:<tag>`.

## modules/home/core.nix

- The portable part: it needs no secret, service, particular user, home
  directory or OS, so the sandbox image uses it alone. Anything that needs a
  login, a secret or a service goes in `machine.nix`. What a project can
  bring goes in neither (AGENTS.md, "Keep the config small").
- `relate.nix` is here because agents read and write `.brain` with it.
- `python3` and `uv` are Neovim's too, so they cost nothing more.
- uv never downloads a Python (`python-downloads = "never"` in
  `~/.config/uv/uv.toml`, which every uv process reads, login shell or not).
  The builds it downloads are for generic Linux and can't start on NixOS or
  in the sandbox image, and uv prefers them to the Nix one once installed.
  uv uses the Python on PATH: `python3` here, or a dev shell's. A project
  that needs another version takes it from Nix (the `uv` template).
- wit authenticates with the gh login or `GH_TOKEN`.
- nix-direnv builds a project's dev shell once, keeps it as a GC root and
  reuses it until `flake.nix` or `flake.lock` change. `hide_env_diff` stops
  the list of changed variables on every `cd`. `.direnv/` is ignored
  globally because it is nix-direnv's cache in every project.
- fzf: Ctrl+R history, Ctrl+T file, Alt+C directory. The colours are the
  Neovim theme's (Geist).
- Both shells are configured because the login shell is bash on Linux and
  zsh on the Macs, and either may be started on either. Aliases reach both.
  `rebuild` is per platform (`modules/nixos.nix`, `modules/darwin.nix`).
- Home Manager's `~/.bash_profile` already sources `~/.profile` and then
  `~/.bashrc`. Don't source `~/.bashrc` again from a login shell: that ran
  every hook (fnox, direnv) twice.
- `manual.manpages.enable = false`: `home-configuration.nix(5)` is rendered
  from every option, on each switch. Option docs:
  https://home-manager-options.extranix.com or nixd.

## modules/home/machine.nix

- `google-cloud-sdk`: fnox's GCP KMS provider uses gcloud's Application
  Default Credentials. `age` is for fnox's age keys.
- `gcloudProject`: the user wants default-rodat as gcloud's project and the
  ADC project and quota project at all times, so the config sets them as
  variables rather than in `~/.config/gcloud`, which gcloud rewrites.
  `CLOUDSDK_CORE_PROJECT` is gcloud's project, and `gcloud auth
  application-default login` writes it into the ADC file as the quota
  project. `GOOGLE_CLOUD_PROJECT` and `GOOGLE_CLOUD_QUOTA_PROJECT` are what
  the Google client libraries read before the ADC file. A variable beats
  `gcloud config set project` (gcloud warns that it is overridden). A
  project that needs another project sets these variables in its `.envrc`,
  or uses `--project` for one command. gcloud's own quota project
  (`billing/quota_project`) is left at its default: setting it makes every
  gcloud call need its API enabled in default-rodat.
- `fnox/config.toml` links to `~/nixos/fnox.toml` in the writable checkout,
  not the flake's copy in the store, so editing secrets needs no rebuild.

## modules/home/claude.nix, codex.nix, pi.nix

- Each is also a package with the same settings (`packages.nix`), so each
  must evaluate on its own.
- Settings are grouped by purpose, one `let` binding per group
  (`modelDefaults`, `tuiDefaults`, `compactionDefaults`, ...), and joined
  with `lib.mkMerge` in the order they are listed. The user asked for this so
  each file reads in order. Put a new setting in the group it belongs to, or
  add a group. Use `mkMerge` here, not `//` or `++`. `++` only joins lists.
  `//` would let a later group silently replace an earlier group's nested key
  (`env`, `permissions`). `mkMerge` merges nested keys deeply, joins lists,
  and fails evaluation if two groups set one key to different values. Other
  modules merge into the same option, for example `rex.nix` adds Claude's
  `hooks`.
- Claude Code takes its MCP servers from `programs.mcp`
  (`enableMcpIntegration`).
- Claude Code gets `brief-me` from `agent-skills` as a single skill; its
  plugins (`lean-code`, `images`) come from the same repo's marketplace
  (`nothumancode`). pi loads the repo's whole `skills/` and `plugins/` trees.
- `claude-channel` exists because nothing but the flag turns on development
  channels: Claude Code 2.1.339 has no environment variable or setting for
  `--dangerously-load-development-channels` (`channelsEnabled` only allows
  channels at all). It asks you to confirm on every start, and no setting
  skips that. The flag takes several values, so the wrapper puts the leading
  bare names first, as `server:<name>`; a name that already has a `:`, such as
  `plugin:x@y`, is passed as it is. Everything from the first option on goes
  to claude unchanged, `--` included. A prompt therefore goes after `--`
  (`claude-channel webhook -- "prompt"`): put first, it would be taken as a
  channel name, and `--` also ends the flag's list of values for claude.
- pi's npm packages are pinned and fetched by Nix. pi loads a local path in
  place, so it installs nothing at start (that took 16 s in a fresh sandbox)
  and every machine runs the same versions. pi provides their peer
  dependencies (its own packages and `typebox`) but nothing else, so a
  runtime `dependency` of a package goes in its `dependencies` list, pinned
  the same way and unpacked into the package's `node_modules`. That only
  works for a dependency with no dependencies of its own; one with a tree
  needs `buildNpmPackage` and a lock, as `agent-telemetry` does. Without
  it pi stops at start with "Cannot find module" (pi-open-tui 0.4.10 needs
  `diff`, jsdiff; `extraPackages` only puts programs on `PATH`). To update
  one, change `version` and `integrity` (`npm view <name>@<version>
  dist.integrity`), and check its `dependencies` in that version's
  `package.json`.
- pi's Radius MCP server signs in through pi's radius provider
  (`auth.provider`): the stored `/login radius` first, otherwise
  `RADIUS_API_KEY`. With neither, pi asks to sign in. Nothing needs the
  variable at activation.
- pi finds `SKILL.md` recursively, including `plugins/<plugin>/skills/`.

## modules/home/agent-telemetry

- Claude Code and pi send traces, metrics and log events to Pydantic
  Logfire's EU region, prompts, responses, tool input and tool output
  included (the `OTEL_LOG_*` flags): the user chose to send all of it. Raw
  API bodies are not sent.
- It is here, imported by `machine.nix`, and not in `claude.nix` or `pi.nix`,
  because it needs `LOGFIRE_TOKEN`. Those two are in `core.nix` and are
  `nix run` packages, which have no fnox config: there Claude Code would
  warn at every start that its header helper failed.
- The token never enters the store, which `cache-push` uploads.
  `logfire-token` takes `$LOGFIRE_TOKEN` (the fnox shell hook exports it),
  otherwise reads it from the global fnox config by path, as `cache-push`
  does, so an agent started outside a shell still gets it. The secret uses
  the gcp-kms provider, so that fallback needs gcloud's ADC. Logfire takes
  the write token as the bare `Authorization` value, without `Bearer`.
- Claude Code runs `otelHeadersHelper` at start and every 29 minutes; it
  only applies to the HTTP protocols. If it fails, Claude Code warns once
  and exports nothing. Traces need `CLAUDE_CODE_ENHANCED_TELEMETRY_BETA` as
  well as `OTEL_TRACES_EXPORTER`. `service.name` is always `claude-code`, so
  `OTEL_SERVICE_NAME` is not set. Claude Code ignores `OTEL_*` variables in a
  project's `.claude/settings.json`, except to turn a signal off.
- `@desek/pi-opentelemetry` imports OpenTelemetry packages that pi doesn't
  provide (pi gives extensions only its own packages and `typebox`), and pi
  installs nothing for a local path. Unpacked like the packages in `pi.nix`,
  it fails with "Cannot find module '@opentelemetry/api-logs'", so
  `buildNpmPackage` builds it with its dependencies from
  `pi-opentelemetry-lock.json`. The lock leaves out its devDependencies
  (`@earendil-works/pi-coding-agent`): a second copy of a pi package breaks
  pi's module mapping. To update: take the new version's `package.json`,
  delete `devDependencies`, run `npm install --package-lock-only
  --ignore-scripts` next to it, copy the `package-lock.json` here, change
  the version and hash, and set `npmDepsHash` from
  `nix run nixpkgs#prefetch-npm-deps -- pi-opentelemetry-lock.json`.
- The extension reads its configuration only from the environment and has
  no header helper, so `pi` on `PATH` is a launcher (`hiPrio` over the
  module's) that exports it and `OTEL_EXPORTER_OTLP_HEADERS`, then runs pi.
  Without a token it says so and sets `PI_OTEL_ENABLE=0`, since the
  extension otherwise probes for a local collector. The launcher runs
  `programs.pi-coding-agent.package` itself, skipping the module's
  `extraPackages` wrapper: if `pi.nix` ever sets `extraPackages`, this needs
  them too. Commands pi runs inherit the `OTEL_*` variables, so an
  OpenTelemetry program started from pi also exports to Logfire.
- The extension calls its HTTP transport `http/protobuf`, but its
  `-otlp-http` exporters send OTLP as JSON. Logfire decodes that as well.

## modules/home/cns.nix

- Upstream's module installs `cns` and runs the daemon as the systemd user
  service `cns.service` (a launchd agent on macOS), the one
  `cns up --install` would write. Don't run `cns up --install`.
- Identity, pairings and grants live in `~/.cns`, outside this config.
  `cns pair` pairs; `cns doctor` checks.

## modules/home/fnox.nix

- In `core.nix` because it needs no secret to install: it decrypts only when
  asked, with the project's `fnox.toml` and a key from the environment.
- The package is `pkgs/fnox` because nixpkgs' fnox is months behind.
- The shell hook goes in both shells, as direnv's does.

## modules/home/relate.nix

- Each agent gets Relate's skills: the one bundled in the binary
  (`package.skill`) and four task guides from relatedb.ai, pinned in
  `pkgs/relate/skills.json` with their relative reference paths intact, so
  agents read them offline.
- pi's Home Manager module has no skills option; pi follows linked skill
  directories, so the skills are linked under its `configDir`.

## modules/home/rex.nix

- `rexWithCompletions`: the upstream package ships no shell completions.
  The native package also provides the terminfo entry and the SSH guard, so
  `rexViaWindowsCli` keeps it underneath the two wrapper scripts.
- `services.rex.package`: upstream runs `programs.rex.package` for the
  server too, with `lib.getExe`. Where the CLI is the Windows one, the
  server must still be the native package.
- `programs.ssh` is enabled without its default config so Rex can add its
  `TERM` fallback and change nothing else.
- The Claude skill and SessionStart hook are what `rex skill setup` would
  install; Home Manager owns `settings.json`, so they are set here. Both are
  stubs that ask the installed rex for its current guide, so a Rex upgrade
  needs no change. The hook tells a session which Rex session and pane it is
  in and prints nothing outside Rex.
- Rex itself runs on Windows on the WSL machine, and its fonts install
  there.

## modules/home/cachix.nix

- `nixos-rodat` signs uploads with its own Cachix-managed key, so pushing
  needs only `CACHIX_AUTH_TOKEN`.
- `cache-push` reads the token from the global fnox config by path, so it
  works outside an interactive shell and loads no secrets from the current
  project. With no arguments it pushes `/run/current-system`; with
  arguments, those store paths. Either way with the runtime closure.
- It uploads only what is in neither this cache nor cache.nixos.org.
  Everything else in the closure goes, generated config files and unfree
  packages included, and anyone with a path's hash can download it: nothing
  secret may be in the store.

## modules/home/doppler.nix

- Credentials stay outside Nix: `doppler login` on the machine.
- The helper is `dg`, not `sg`: `sg` is the system's group-switching command
  on Linux. `usage` validates its arguments from the `#USAGE` lines; Doppler
  handles flags, environment and local setup.

## modules/home/gh.nix

- Git picks the identity from the repo's remote URL
  (`hasconfig:remote.*.url`), so clones from the work host commit as the
  work account. A repo with no matching remote, such as a fresh `git init`,
  uses `defaultHost`'s.
- Tokens are not managed here: anything in Nix is world-readable in the
  store, and a Nix-owned `hosts.yml` would be read-only, which breaks
  `gh auth login`. Log in once per host with
  `gh auth login --hostname <host>`.
- HTTPS with gh's credential helper, because SSH is unreliable behind
  Zscaler.
- `push.autoSetupRemote`: agents push worktree branches without `-u`.
  `pull.rebase` with `autoStash` and `updateRefs`: no merge commits or
  prompts, and stacked branches move with the rebased one. `rerere`: a
  conflict resolved once is replayed.

## modules/home/mise.nix

- Upstream owns the binary and the shell hooks. Its installers
  (`mise.run/bash`, `mise.run/zsh`) append a hook to an rc file; `HOME` is
  pointed at `$XDG_STATE_HOME/mise-installer` for the run, so they write
  there instead of Home Manager's read-only `~/.bashrc` and `~/.zshrc`,
  which source those files.
- Each installer also downloads the binary, so the second runs only when its
  hook file is missing.
- `glibc.bin` is on the installer's PATH for `ldd`, which it uses to detect
  musl. Home Manager's activation PATH already has sh, coreutils and grep.
- It runs at activation, which sandboxes skip, so it is in `machine.nix`.

## modules/home/npm.nix

- `~/.npmrc` is read-only: `npm config set` and `npm login` won't work;
  change settings here.
- The registry token is `${GHE_NPM_TOKEN?}`, which npm fills from the
  environment. The `?` makes an unset variable an empty string instead of
  the literal text. It must be a classic personal access token with
  `read:packages`: GitHub's npm registry rejects gh's OAuth token.

## modules/home/neovim

- Plugins, parsers and language tools all come from nixpkgs. There is no
  lazy.nvim or Mason: their runtime downloads don't work on NixOS or through
  Zscaler. The Lua config beside `default.nix` is plain Lua; edit it, then
  rebuild.
- `extraPackages` are appended to Neovim's PATH, so a project's own versions
  (dev shell, `node_modules`) win.
- Size: editor, plugins and parsers are about 65 MB; the language tools are
  most of the rest (about 300 MB), which is what `languageTools` turns off.
  Check a new tool's closure with `nix path-info -Sh`. vtsls was replaced by
  typescript-language-server because it brought 250 MB with a second
  Node.js. There are no Rust tools: rustfmt alone brings rustc and LLVM,
  1.9 GB, and a Rust project's dev shell has them.
- `waylandSupport = false`: wl-clipboard is 200 MB with its dependencies and
  nothing here uses it. WSL goes through `clip.exe`
  (`lua/config/clipboard.lua`), macOS has pbcopy, and elsewhere Neovim uses
  OSC 52 or a `wl-copy` already on PATH.
- `nerdFont`: icons need a Nerd Font in the terminal or a symbol fallback
  (Rex has one). Set it false for plain ASCII.
- `nixdOptionsFrom`: nixd completes NixOS or nix-darwin and Home Manager
  options from one configuration of the checkout in `~/nixos`
  (`lua/config/lsp.lua`). It names `rodat` and `studio`; renaming either in
  `flake.nix` means renaming it here. Without the checkout nixd keeps its
  defaults.
- `uv` and `python3` give uv a Nix-native Python for PEP 723 scripts.

## pkgs/fnox, pkgs/relate

- Both are upstream's release binaries. nixpkgs' fnox trails by months, and
  building it from source compiles hundreds of crates for over ten minutes,
  which froze the WSL machine. nixpkgs has no relate.
- `update.sh [version]` rewrites `sources.json`; then rebuild.
- fnox on Linux is the static musl build: every provider except FIDO2, which
  needs libudev. The archive holds the bare binary (`sourceRoot = "."`).
- relate on Linux is the glibc build (there is no static one), so
  `autoPatchelfHook` patches its interpreter and libgcc_s.
- Linux binaries are stripped (22 of 88 MB for fnox, 5 of 37 MB for relate).
  macOS binaries are signed and stay as they are.
- relate sits in `libexec` beside a `.relate-package-managed` marker, so
  `relate upgrade` names the Nix way instead of replacing a store file. The
  install check confirms it refuses before any download.
- The wrapper turns relate's telemetry off unless `RELATE_TELEMETRY` is
  already set. That variable outranks `relate telemetry on`, so set
  `RELATE_TELEMETRY=1` to send metrics.
- `relate.skill` is the skill built into the binary, without its
  `.relate-installed` marker. relate then treats the linked copy as foreign:
  `relate skill install` and `remove` leave it alone, and
  `relate skill check` doesn't call it drift.

## templates/

- Each template's `AGENTS.md` has a shared part before `## This project`
  that must be identical in all of them (`checks.templates-agents-md`), and
  a project part that explains that template's `flake.nix`. A template's
  `flake.nix` has no comments either: a nuance of a template goes in its
  `AGENTS.md`, which the new project keeps.
- CI builds every template from scratch (`.github/workflows/templates.yml`).
- Every template takes nixpkgs-unstable from the channel's tarball: updated
  once Hydra has built it, served from the NixOS CDN, and fetched without
  GitHub's rate limits.
