---
name: machine-setup
description: Set up, check or repair a machine that uses this repo (NixOS-WSL, NixOS, or a Mac with nix-darwin). Covers bootstrap (Nix, Zscaler trust, cloning, binary caches), applying the config and pushing it to our Cachix cache (nixos-rodat), and every login and per-machine step (GitHub, gcloud, fnox, Cachix, Claude Code, pi, the npm registry, Docker, cns, Rex, fonts). Use for a new or reinstalled machine, "set up this machine", "what's left to set up", or when a login or background service seems broken.
---

# Machine setup

The user doesn't want to remember any of this. Work out what's missing, do what you
can yourself, and give them one step at a time for the rest.

## Workflow

1. **On the machine being set up**, with the repo cloned: run
   `bash .agents/skills/machine-setup/scripts/doctor.sh` from `~/nixos` (about 30 s;
   `--no-eval` skips the config check). It changes nothing and never prints secrets.
   Each line is `STATUS ITEM DETAIL`, and each `todo` ITEM has a section under
   [Items](#items) (`gh:<host>` → `gh`, `pi:<provider>` → `pi`, and so on).
   **Without the repo**, either because the machine is new or because you're helping
   from another machine: follow [Bootstrap](#bootstrap), and have the user run
   commands there and paste the output back.
2. Fix `todo` items from the top, because later items often wait on earlier ones
   (`skip`). Re-run the doctor after each fix. Mention `warn` lines without insisting.
   You're done when nothing is `todo`.
3. Do the steps that need no human yourself: rebuilding, `cache-push`, restarting
   services, editing the repo, checking. Hand over anything that needs a browser, a secret typed at a
   prompt, Windows (PowerShell or Explorer), or a sudo password. Give the exact
   command and one line on what it's for, then wait until they say it's done.
4. Finish with a short summary: what's done, anything left, and whether they need to
   open a new terminal.

### Rules

- Never print, echo or ask for a secret in the chat, since it would end up in the
  transcript. Logins happen in the user's terminal, and keys are typed at hidden
  prompts.
- Before a rebuild, run `git -C ~/nixos status --short`. If there are changes you
  didn't make, ask first: a rebuild applies them too, and another agent may be in
  the middle of something.
- Use `sudo` only if `sudo -n true` succeeds. Otherwise give the command to the user.
- Don't commit or push unless asked. You may add a machine entry under `hosts/` when
  setup needs one (see [config](#config)), but tell the user.
- After every successful switch or `rebuild`, run `cache-push` so other machines
  download what this one built (see [cache-push](#cache-push)). Never skip the
  binary caches: [binary-caches](#binary-caches) and the Cachix items are `todo`,
  not optional.
- After a rebuild, open a new terminal for changed environment variables and
  group memberships. Changes to secrets in `fnox.toml` don't need a rebuild.
- Anything that restarts WSL (`wsl -t`, `wsl --shutdown`) also ends this agent
  session. Say so before handing it over, and tell the user to run the doctor
  again afterwards.

## Platforms

| Machine | Config (listed in `flake.nix`) | `rebuild` runs |
|---|---|---|
| NixOS-WSL | `nixosConfigurations.rodat` (`hosts/wsl.nix`) | `nh os switch` |
| NixOS | `nixosConfigurations.<name>` (`hosts/<name>/`) | `nh os switch` |
| Mac Studio, Mac mini | `darwinConfigurations.studio` / `.mini` (`modules/darwin.nix`) | `nh darwin switch` |

Other Linux distributions aren't supported: the config is NixOS or nix-darwin
with Home Manager inside. On Windows, use the NixOS-WSL distro.

`rebuild` exists once the config is applied. Before that, use the commands in
[First switch](#first-switch).

## Bootstrap

This order gets a fresh machine to the point where the doctor can run. Steps that
don't apply are skipped.

1. NixOS-WSL only, in PowerShell on Windows: download `nixos.wsl` from
   https://github.com/nix-community/NixOS-WSL/releases/latest, then
   `wsl --install --from-file nixos.wsl` and open it with `wsl -d NixOS`. You start
   as the user `nixos`; the first switch renames it to `rodat`.
2. Behind Zscaler, trust its root: see [tls](#tls).
3. Macs: install Nix (see [nix](#nix)).
4. Until the config enables flakes:
   `export NIX_CONFIG='experimental-features = nix-command flakes'`.
5. Clone the private repo: see [repo](#repo).
6. Run the [First switch](#first-switch).
7. Start an agent in `~/nixos` (`claude` or `pi`, both installed by the config) and
   run the doctor.

### First switch

- **NixOS-WSL**, as `nixos`, in the clone (follow NixOS-WSL's procedure for
  changing the default user):

  ```sh
  nix run nixpkgs#nh -- os boot "$PWD#rodat"
  ```

  Then in PowerShell (if the distro has another name, use that instead of NixOS):
  `wsl -t NixOS; wsl -d NixOS --user root exit; wsl -t NixOS`. Open NixOS again, and
  you're `rodat` with Zscaler trusted. Then move the clone in and remove the old user's
  files:

  ```sh
  sudo mv /home/nixos/nixos ~/nixos && sudo chown -R rodat:users ~/nixos && sudo rm -rf /home/nixos
  ```

- **NixOS**, after adding the host (see [config](#config)):
  `nix run nixpkgs#nh -- os switch "$HOME/nixos#<hostname>"`.
- **Mac**, as `rodat`, with the clone at `~/nixos`:

  ```sh
  nix run nixpkgs#nh -- darwin switch ~/nixos#studio   # or #mini
  ```

  nix-darwin takes over `/etc/nix/nix.conf`, `/etc/zshrc` and `/etc/bashrc`. If the
  Nix installer changed them, the first activation stops and names each file; move
  it aside as it says (`sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin`) and run the
  switch again. Open a new terminal afterwards.

On NixOS and macOS, `nh` builds as the user and uses sudo only to activate. Plain
`sudo nixos-rebuild` can't read a git checkout the user owns.

## Items

### systemd-user
cns runs as a systemd user service. On macOS it's a launchd agent, which
needs nothing set up, so the doctor reports `user-services` instead.
- Headless machines: `loginctl enable-linger $USER`.

### nix
- Macs: the official installer,
  `sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)`. Not
  Determinate Nix: nix-darwin manages the daemon and `nix.conf` itself.
- "Flakes aren't enabled" before the first switch is expected; use `NIX_CONFIG` as
  in [Bootstrap](#bootstrap) step 4. After the first switch the config enables
  flakes (in `/etc/nix/nix.conf`).
- "Daemon not reachable": `sudo systemctl restart nix-daemon`; on macOS
  `sudo launchctl kickstart -k system/org.nixos.nix-daemon`.

### tls
Zscaler re-signs TLS on the work network. The root is
`modules/zscaler/zscaler-root.crt`: SHA-256
`B5:CA:18:B6:68:D1:D8:5B:51:E9:64:EE:06:40:7B:0D:88:E4:8D:F6:DA:AB:D5:9E:93:F5:B7:4C:29:22:99:97`,
Windows thumbprint (SHA-1) `0D23EE8F0F0560B9F68F2437C526D3CDF1FAF0C5`.

Get the file:
- On WSL, export it from Windows. Windows matches it by thumbprint, which also
  verifies it:

  ```sh
  powershell.exe -NoProfile -Command '$c = Get-ChildItem Cert:\LocalMachine\Root, Cert:\CurrentUser\Root | Where-Object Thumbprint -eq "0D23EE8F0F0560B9F68F2437C526D3CDF1FAF0C5" | Select-Object -First 1; if (-not $c) { exit 1 }; "-----BEGIN CERTIFICATE-----"; [Convert]::ToBase64String($c.RawData, "InsertLineBreaks"); "-----END CERTIFICATE-----"' | tr -d '\r' > ~/zscaler-root.crt
  ```

- Elsewhere, copy it from the repo on another machine, or get it from IT. Check its
  fingerprint with `openssl x509 -in FILE -noout -fingerprint -sha256`.

Trust it:
- **NixOS before the first switch**: `/etc/ssl` is read-only, so trust it until the
  next boot. The config makes it permanent.

  ```sh
  cat /etc/ssl/certs/ca-certificates.crt ~/zscaler-root.crt > ~/ca-bundle.crt
  sudo systemctl set-environment NIX_SSL_CERT_FILE=$HOME/ca-bundle.crt && sudo systemctl restart nix-daemon
  export NIX_SSL_CERT_FILE=~/ca-bundle.crt SSL_CERT_FILE=~/ca-bundle.crt GIT_SSL_CAINFO=~/ca-bundle.crt \
    NODE_EXTRA_CA_CERTS=~/ca-bundle.crt CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE=~/ca-bundle.crt
  ```

  After the first switch: `sudo systemctl unset-environment NIX_SSL_CERT_FILE` and
  `rm ~/ca-bundle.crt ~/zscaler-root.crt`. On NixOS-WSL the restart already clears the
  first, and `/home/nixos` is removed anyway.
- **NixOS after the first switch**: the host sets `zscaler.enable = true`; see
  [zscaler-config](#zscaler-config).

### repo
The repo is private, so log in to GitHub before cloning. Before the config is
applied, run gh and git with `nix shell`:

```sh
nix shell nixpkgs#gh nixpkgs#git -c gh auth login --hostname github.com --git-protocol https --web
nix shell nixpkgs#gh nixpkgs#git -c gh repo clone nothumancode/nixos ~/nixos
```

### binary-caches
Every machine pulls from the caches in `modules/caches.nix`, the only
list of them: numtide's (Claude Code and pi), nixpkgs-python's (CPython for
projects from the uv template) and our own nixos-rodat (whatever `cache-push`
uploaded from any machine). Without them a switch rebuilds what was
already built.

`modules/common.nix` adds them to the system's `nix.conf`, so the first switch or
a `rebuild` fixes this. Don't put them in `~/.config/nix/nix.conf`, `NIX_CONFIG`
or `--option`, because the daemon ignores substituters from users it doesn't
trust. Don't run `cachix use` either. To add a cache, add it to
`modules/caches.nix`.

### config
- **Never applied**: see [First switch](#first-switch).
- **Differs from the repo**: check `git status` (see [Rules](#rules)), then
  `rebuild`. If the build fails, read the error. TLS errors mean [tls](#tls).
- **Doesn't evaluate**: run the command the doctor shows. Flakes only see files
  git tracks, so a new file needs `git add -N <file>`. If the error comes from
  someone else's uncommitted change, tell the user instead of fixing it.
- **No entry for this machine** (a new NixOS host or Mac). `flake.nix` lists
  every machine. A new file needs `git add -N` before the flake sees it.
  - New NixOS host: save the installer's `hardware-configuration.nix` (from
    `/etc/nixos`) as `hosts/<name>/hardware.nix`, add this `default.nix` beside
    it, and list the host under `nixosConfigurations` in `flake.nix`:
    `<name> = nixos "<name>" { module = ./hosts/<name>; };` (with
    `user = "<user>";` if the user isn't rodat, as for the Beelink).

    ```nix
    {
      imports = [ ./hardware.nix ];

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "<name>";
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      # zscaler.enable = true;   # on the work network
      system.stateVersion = "26.05"; # the NixOS release first installed; never change it
    }
    ```

    A user created by the installer keeps its password; otherwise run
    `sudo passwd <user>`. A machine that already runs NixOS keeps only what this
    file declares: first carry over the rest of its `/etc/nixos/configuration.nix`
    (boot loader, hostname, desktop, networking, locale, the user's other groups,
    `stateVersion`), or the switch removes it.

  - New Mac: add its name to the list under `darwinConfigurations` in
    `flake.nix`. The Macs share `modules/darwin.nix` and have no file of their
    own. CI only has aarch64-darwin runners, and `modules/darwin.nix` sets that
    platform, so an Intel Mac needs its own `nixpkgs.hostPlatform` and builds
    locally.

### zscaler-config
The machine's config needs `zscaler.enable = true` in the host's file under
`hosts/` (`hosts/wsl.nix` already has it), then `rebuild`. It's a NixOS option
(`modules/zscaler`): the Macs aren't behind Zscaler, and nix-darwin has no such
option.

### hm-activation
Read `journalctl -u home-manager-$USER -n 50` (on macOS, Home Manager activates
inside `nh darwin switch`, so its output is there). If a file Home Manager
manages already exists, it should have been moved aside as `<file>.hm-backup`.
If that backup already exists, move it aside and retry activation.

### gh
The user runs `gh auth login --hostname <host> --git-protocol https --web`. Use the
work account for `leadforensics.ghe.com`. git uses gh for HTTPS credentials, and
`modules/home/gh.nix` picks the commit identity from each repo's remote.

### gcloud
The user runs `gcloud auth login`, with the account that has access to the
`default-rodat` project (itstomasroda@gmail.com). If no browser opens, use the URL
it prints.

### gcloud-project
The config sets the project with `CLOUDSDK_CORE_PROJECT` (`modules/home/machine.nix`).
If the project is wrong, the shell predates the switch: open a new terminal or
log in again. A project that needs another project sets it in its `.envrc`.

### adc
For fnox's GCP KMS provider, run `gcloud auth application-default login` with
an account that can use the key configured in `fnox.toml`. It writes default-rodat
as the quota project. For an ADC file written before the switch, run
`gcloud auth application-default set-quota-project default-rodat`. This is not
required for the first switch or to decrypt with a matching age identity.

### npm-registry
The registry only accepts a **classic** personal access token with
`read:packages`; gh's token doesn't work. The user creates one at
https://leadforensics.ghe.com/settings/tokens/new (classic), then runs
`fnox set GHE_NPM_TOKEN` in `~/nixos` and enters it at the hidden prompt.
Pass it just to npm: `GHE_NPM_TOKEN="$(fnox get GHE_NPM_TOKEN)" npm install`.

### cachix
`cache-push` reads `CACHIX_AUTH_TOKEN` from the environment or fnox. If cachix.org
rejects it, the user creates a personal token at
https://app.cachix.org/personal-auth-tokens (the doctor's check only accepts personal
tokens), then runs `fnox set CACHIX_AUTH_TOKEN` in `~/nixos`.

### cache-push
The running system isn't in
nixos-rodat.cachix.org yet. Run `cache-push` yourself; it needs no sudo. It uploads
only paths that are in neither nixos-rodat nor cache.nixos.org, so after the first
push it's usually quick. `cache-push <path>` pushes other builds, such as `./result`.

### claude
The user runs `claude auth login`, with the claude.ai subscription.

### pi
The user runs `pi auth login <provider>`. openai and radius sign in through the
browser; add `--no-browser` for a device code. openrouter asks for its API key at a
hidden prompt.

### docker-group
The user is in the `docker` group, but this session started before that. Open a
new terminal and check with `id -nG`. On WSL, if it's still missing, run
`wsl -t <distro>` in PowerShell; this closes every terminal in that distro,
including this agent.

### docker
Only on NixOS; on a Mac the user installs Docker Desktop or OrbStack. Read `systemctl status docker` and `journalctl -u docker -n 30`. On
WSL, a warning that the CLI talks to another engine means Docker Desktop's
integration is on for this distro. Turn it off in Docker Desktop under Settings >
Resources > WSL integration (see the comment in `hosts/wsl.nix`).

### cns
`cns.service` runs the cns daemon (`modules/home/cns.nix`); on macOS it's the
launchd agent `com.thehumanworks.cns`. Run `cns doctor` and read
`journalctl --user -u cns -n 20`. On WSL, "Port ... is in use" with no process
here holding it means another distro's daemon: WSL2 distros share one network stack,
so give this machine's daemon its own `services.cns.port`, as `hosts/wsl.nix` does.
Don't run `cns up --install`. Pairing devices (`cns pair`) is up to the user.

### rex
On the NixOS-WSL host, `rex` runs the Windows `rex.exe` selected in
`hosts/wsl.nix`. Check `rex whoami --json`: the Windows endpoint starts
with `npipe:`. The distro's separate Linux `rex.service` serves the `cns`
forward; restarting it won't fix the Windows client. Other hosts use native Rex.

### font-windows
Windows terminals need GeistMono Nerd Font installed on Windows. Copy it to the
user's Downloads folder and open that folder for them:

```sh
src=$(nix build --no-link --print-out-paths nixpkgs#nerd-fonts.geist-mono)/share/fonts/opentype/NerdFonts/GeistMono
dst=$(wslpath "$(cd /mnt/c && cmd.exe /c 'echo %USERPROFILE%' | tr -d '\r')")/Downloads/GeistMono
mkdir -p "$dst" && cp "$src"/GeistMonoNerdFontMono-*.otf "$dst"/ && explorer.exe "$(wslpath -w "$dst")"
```

The user selects all the files, right-clicks, and chooses Install. Then they set
the terminal font to "GeistMono Nerd Font Mono", for example in Windows Terminal's
profile settings.
