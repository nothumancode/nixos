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
  (shell scripts, Lua) are part of the program and stay.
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
  `hosts/sandbox/home.nix` sets `programs.micro.languageTools`, so it imports
  `modules/home/micro` as well as `core.nix`, which imports it too.

## flake.nix

- Every input except `nixos-wsl` follows our nixpkgs.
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

## packages.nix

- `nix run .#<name>` installs and activates nothing. CI caches each package,
  so it mostly downloads.
- `relate` is here, not in the Home Manager config, because only agents use
  it, to read and write `.brain`: the `brain` script runs `nix run .#relate`
  when relate isn't on PATH.

## modules/caches.nix

- The only list of binary caches, as URL = public key. `modules/common.nix`
  applies it, `hosts/sandbox/image.nix` writes it into the image, and CI and
  the machine-setup doctor read it with `nix eval -f` before anything is
  built. `cachix use` edits configuration this flake doesn't read.
- `cache.numtide.com`: prebuilt Claude Code and pi (the `llm-agents`
  input).
- `nixpkgs-python.cachix.org`: every CPython release, for projects from the
  `uv` template. Without it Nix compiles Python.
- `nixos-rodat.cachix.org`: ours, what CI uploads (`.github/workflows/build.yml`).
  Machines only pull; nothing on them pushes.

## modules/common.nix

- `warn-dirty = false`: agents edit `~/nixos` all the time, and every nix
  command there would warn.
- nh builds as the user and uses sudo only to activate, which a user-owned
  git checkout needs. `programs.nh.flake` names the configuration
  (`#${configName}`) because nh would otherwise look for the hostname.
- `nh clean` runs weekly: keeps the last 5 generations and those of the last
  14 days, collects garbage and hard-links identical files. `--no-gcroots`
  leaves result links and direnv's dev shells alone, so nothing in use goes.
- Geist Mono Nerd Font is the terminal font. On NixOS it serves Linux GUI
  apps, WSLg included; a Windows terminal needs the font installed on
  Windows.
- `backupFileExtension`: Home Manager moves aside a file it would replace
  instead of failing, such as a `~/.gitconfig` written before the first
  switch.

## modules/nixos.nix

- The `docker` group gives Docker without sudo, which is root-equivalent.
- No vim in `systemPackages`: every user has micro, and root keeps nano.
- `environment.defaultPackages` is NixOS's default list without perl, which
  is a language runtime (AGENTS.md, "Keep the config small"). The guard in
  `modules/home/core.nix` checks only the user's profile, not the system's.
- `documentation.nixos.enable = false`: the manual and `configuration.nix(5)`
  are rendered from every option of every module, which cost evaluation time
  and memory on each switch. Options are on search.nixos.org (`nh search`).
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
    (Claude Code, pi's runtime, a Node a tool downloads). nixpkgs' node, bun and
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
  that makes TLS connections with Node or Bun needs the variable itself.
- SSH is unreliable through the proxy, which is why git uses HTTPS
  (`modules/home/gh.nix`).

## hosts/wsl.nix

NixOS-WSL options: https://github.com/nix-community/NixOS-WSL

- `max-jobs = 4`, `cores = 4`: the VM has 16 threads and 11 GiB of RAM. With
  Nix's defaults 16 builds of 16 compiler processes each ran at once, and a
  rebuild that compiled a Rust program from source froze the machine.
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
secrets move to Doppler.

- `tomas` has UID 1000 and `/home/tomas` already; NixOS keeps both. Linger,
  from the previous configuration, keeps tomas's user services running with
  no one logged in. The `tss` group is for Setec, which uses the kernel TPM
  resource manager (`/dev/tpmrm0`).
- `rodat` is a second account from the previous configuration (UID 1001),
  with no Home Manager and no sudo.
- Sleep and hibernate are off so the machine stays reachable.
- GNOME Keyring provides the Secret Service; gpg-agent stays the SSH agent.
- Hyprland is optional: the default target is a text login.
- `max-jobs = 1`: 13 GiB of RAM.

## hosts/sandbox/home.nix

- `core.nix` only, as root. Secrets come from the platform as environment
  variables (Modal Secrets, Vercel environment variables):
  `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` for Claude Code;
  `ANTHROPIC_API_KEY`, `OPENAI_API_KEY` or `OPENROUTER_API_KEY` for pi;
  `GH_TOKEN` for gh and git. Each is optional: the config reads none of them,
  so a missing one only leaves that tool signed out.
- `languageTools = false`: micro's language servers and formatters are about
  200 MB. Agents in a sandbox use the project's own tools, and a smaller
  image starts sooner.
- `IS_SANDBOX=1` lets Claude Code skip permission prompts as root
  (`--dangerously-skip-permissions`), which it allows only in sandboxes.

## hosts/sandbox/image.nix

- The image is the Home Manager generation already applied: every file of
  `home-files` is linked into `/root` as `home-manager switch` would link it,
  and `~/.nix-profile` points at the generation's packages. The rest of
  activation (systemd, onChange hooks) has nothing to do in a fresh
  container, so nothing in `core.nix` may depend on activation. Sandboxes
  aren't switched; a new image replaces them.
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
- Written from scratch on 2026-12-09, at the user's request: the agents,
  git, direnv and a light editor, with no language runtime on PATH. The user
  signs in to each tool as needed, so there are no API-key wrappers. Claude
  Code and pi keep their own config; the only agent settings are atuin's
  hooks, extensions and MCP server, which `atuin.nix` adds on machines.
- `home.extraProfileCommands` runs in the `home-path` build. It fails when
  `$out/bin` holds a runtime or package manager, whichever package brought
  it, so a dependency that drags one in is caught too. The patterns must
  match whole names (`grep -xE`).
- ripgrep and fd: without them on PATH, pi downloads its own copies.
- nix-direnv builds a project's dev shell once, keeps it as a GC root and
  reuses it until `flake.nix` or `flake.lock` change. `hide_env_diff` stops
  the list of changed variables on every `cd`. `.direnv/` is ignored
  globally because it is nix-direnv's cache in every project.
- Both shells are configured because the login shell is bash on Linux and
  zsh on the Macs, and either may be started on either. Aliases reach both.
  `rebuild` is per platform (`modules/nixos.nix`, `modules/darwin.nix`).
- Home Manager's `~/.bash_profile` already sources `~/.profile` and then
  `~/.bashrc`. Don't source `~/.bashrc` again from a login shell: that runs
  every hook (direnv, atuin) twice.
- `manual.manpages.enable = false`: `home-configuration.nix(5)` is rendered
  from every option, on each switch. Option docs:
  https://home-manager-options.extranix.com.
- `programs.man.enable` and `xdg.mime.enable` are off: on Linux they put
  man-db and shared-mime-info on PATH, and the OS has its own `man`.

## modules/home/claude-code.nix

- Claude Code from `llm-agents`, through Home Manager's module so that other
  modules can add settings and MCP servers to it (`atuin.nix`).
- `mutableSettings = true`: activation merges the declared settings into a
  writable `~/.claude/settings.json` (jq; declared keys win, arrays are
  replaced) instead of linking a read-only file, so `/config`, `/model` and
  permission answers can still be saved. With no settings declared, as in the
  sandbox, nothing is written.
- `mcpServers` become a plugin named `hm`, linked under `~/.claude/skills`,
  which Claude Code 2.1.157 or later loads; `~/.claude.json` stays Claude
  Code's own.

## modules/home/machine.nix

- Every machine: `core.nix`, Doppler, which needs a login, and atuin, which
  runs a daemon and wires itself into Claude Code and pi.

## modules/home/atuin.nix

- In `machine.nix`, not `core.nix`: agents in a sandbox run shells that
  don't use the history, atuin is about 100 MB, and its daemon is a
  background service.
- What `atuin setup` would write, made declarative, at the user's request on
  2026-12-10: the daemon, thread capture, and the hooks and MCP server of
  Claude Code and pi. `atuin setup` itself edits `config.toml`,
  `~/.claude/settings.json`, `~/.claude.json`, pi's `mcp.json` and the shell
  rc files, which Home Manager or the agents own here; don't run it.
- `enter_accept = true`: atuin writes it into the `config.toml` it creates on
  a new install, but Home Manager owns that file here, and atuin's built-in
  default is false. Set, Enter runs the chosen command as on any other
  install; Tab still puts it on the prompt.
- `update_check = false`: updates come with `flake.lock`, and the check is a
  request to atuin's server from the search screen.
- `search.shells = "all"`: the default (`auto`) shows only the current
  shell's commands, and both bash and zsh are in use.
- `daemon.enable`: Home Manager runs `atuin daemon start` as a systemd user
  service started by its socket on Linux, and as a launchd agent on macOS,
  instead of atuin's own `autostart`. Shells and hooks hand each command to
  the daemon, which writes it, keeps the index for
  `search_mode = "daemon-fuzzy"`, and syncs after `atuin login`. Without it
  they still save locally, but print "no daemon is running" every time.
- `threads.capture`: the daemon reads Claude Code's and pi's transcripts
  (`~/.claude/projects`, `~/.pi/agent/sessions`) as they change and keeps
  each session as a thread:
  prompts, replies and, with `capture_tools` (on by default), tool calls and
  their results, minus the secrets atuin recognises. After `atuin login` they
  sync with the history, end-to-end encrypted. `atuin threads import` takes
  in sessions from before capture was on.
- Claude Code: `atuin hook claude-code` on PreToolUse, PostToolUse and
  PostToolUseFailure for Bash records each command it runs in the history,
  with author `claude-code`, its exit code, duration and the tool call's
  description. The MCP server (`atuin mcp`) gives it `atuin_history`,
  `atuin_threads_*` and `atuin_output*`. Home Manager's plugin is named `hm`,
  so Claude Code lists the server as `plugin:hm:atuin`.
- The hooks merge into a writable `settings.json` (`claude-code.nix`): for
  these three events the declared list replaces whatever the file had, and
  removing them from here leaves them in the file until deleted by hand.
- pi, wired in at the user's request on 2026-12-10 ("Connect pi"), through
  two extensions in `~/.pi/agent/extensions`. `atuin.ts` is the one `atuin
  hook install pi` writes, generated at build time so it follows atuin's
  version, with the `atuin` it runs replaced by the store path
  (`--replace-fail` stops the build if upstream changes that call). It
  records each bash command pi runs with author `pi`, also when pi wasn't
  started from an atuin shell. `atuin-mcp.ts` registers the MCP server with
  `pi.registerMcpServer` instead of writing `~/.pi/agent/mcp.json`, which pi
  itself edits (`pi mcp add`, `/mcp`). pi reaches MCP tools through
  `codemode` scripts (`tools.mcp__atuin__atuin_history(...)`) by default.
  `/mcp` in a session lists the server; `pi mcp list` doesn't, because shell
  commands don't load extensions. The daemon captures pi's sessions as
  threads like Claude Code's.
- Output capture (`atuin config enable output-capture`, a pty proxy) is off,
  so `atuin_output*` find nothing.

## modules/home/doppler.nix

- Credentials stay outside Nix: `doppler login` on the machine.
- The CLI alone: the `dg` helper went on 2026-12-09 at the user's request;
  `doppler secrets get NAME --plain` does the same.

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
- `gitMinimal`: 154 MiB against 386 MiB. The full git adds Perl and Python
  for git-send-email, git-svn and git-p4, and Perl would be a runtime on
  PATH.
- `push.autoSetupRemote`: agents push worktree branches without `-u`.
  `pull.rebase` with `autoStash` and `updateRefs`: no merge commits or
  prompts, and stacked branches move with the rebased one. `rerere`: a
  conflict resolved once is replayed.

## modules/home/micro

- micro rather than nano: the user wanted something tiny with syntax
  highlighting, and formatters and completions for Nix, Python, TypeScript
  and Bash. nano can't talk to a language server; micro's Lua plugins can
  (mlsp).
- `languageTools` turns off the plugins and the wrapper (about 200 MB):
  micro keeps its syntax highlighting and settings. The sandbox image turns
  them off.
- The wrapper appends nixfmt, ruff, shfmt and shellcheck to micro's PATH
  (`--suffix`): they stay off the user's PATH, and a dev shell's versions
  come first.
- The language servers are store paths in `mlsp-settings.lua`, not found on
  PATH: a project's TypeScript 5 `tsc` has no `--lsp`. Only native servers:
  nil, ty and TypeScript 7's `tsc --lsp --stdio`. There is none for Bash:
  bash-language-server needs Node.js.
- `autofmt.lua` registers its option in `preinit()`. micro runs `init()`
  after the buffers open, so an option registered there is missing from their
  settings, and `onSave` never formatted.
- Formatting runs `micro-format` on the saved file, then `Buffer:ReOpen()`.
  ReOpen applies the difference as one undoable change, and the language
  servers receive it as an edit.
- `mlsp-spec-fixes.patch` fixes four bugs in mlsp 3312ee0 (worth sending
  upstream):
  - `documentationFormat = {}` is encoded as an object, and nil rejects the
    initialize request.
  - didSave went to every server. nil, which doesn't ask for it, exits.
  - Requests from the server went unanswered. tsc answers nothing until its
    `client/registerCapability` is answered.
  - No pull diagnostics: TypeScript 7 offers only `textDocument/diagnostic`.
    ty offers it too and cancels a request that a newer edit supersedes; the
    patch ignores those cancellations.
- `clipboard = "terminal"` on Linux: OSC 52 through the terminal, because
  WSL and SSH sessions have no xclip or wl-copy. macOS has pbcopy.
- Two-space indentation, four for Python (`ft:python`). micro's ftoptions
  plugin keeps tabs in Go and Makefiles.

## pkgs/relate

- Upstream's release binary: nixpkgs has no relate.
- `update.sh [version]` rewrites `sources.json`; then rebuild.
- On Linux it is the glibc build (there is no static one), so
  `autoPatchelfHook` patches its interpreter and libgcc_s. The binary is
  stripped (5 of 37 MB). macOS binaries are signed and stay as they are.
- relate sits in `libexec` beside a `.relate-package-managed` marker, so
  `relate upgrade` names the Nix way instead of replacing a store file. The
  install check confirms it refuses before any download.
- The wrapper turns relate's telemetry off unless `RELATE_TELEMETRY` is
  already set. That variable outranks `relate telemetry on`, so set
  `RELATE_TELEMETRY=1` to send metrics.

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
