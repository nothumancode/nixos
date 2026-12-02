# nixos

NixOS and Home Manager configuration for rodat. The same Home Manager setup
runs on NixOS hosts (including NixOS-WSL) and, standalone, on any other Linux
distribution with Nix.

```
flake.nix               nixosConfigurations (NixOS) and homeConfigurations (other Linux)
hosts/wsl/              NixOS-WSL: WSL, Zscaler and the Windows Rex CLI
modules/nixos/          shared by every NixOS host: Nix, user, Home Manager, nh, Docker, fonts
modules/home/           shared by every machine: shell, git/gh, Neovim, Claude, pi, Rex, ...
modules/home/standalone.nix   only for Linux without NixOS
modules/zscaler/        opt-in trust for the Zscaler root CA (`zscaler.enable`)
secrets/                sops files encrypted with GCP KMS (.sops.yaml); see Secrets below
.agents/skills/         instructions for coding agents (also linked from .claude/skills/)
```

After the first switch, `rebuild` applies changes: `nh os switch` on NixOS,
`nh home switch` elsewhere. The checkout is expected at `~/nixos`.

## Another Linux distribution

1. Install Nix as a multi-user install, e.g. with the
   [official installer](https://nixos.org/download/).
2. Clone this repository to `~/nixos`.
3. Switch, backing up the distribution's dotfiles (such as `~/.bashrc`) that
   Home Manager takes over:

   ```sh
   nix --extra-experimental-features 'nix-command flakes' \
     run --inputs-from ~/nixos home-manager -- switch -b backup --flake ~/nixos
   ```

   This builds `homeConfigurations."$USER@$(hostname)"`, or `homeConfigurations.$USER`
   if there is none. `rodat` covers x86_64 machines where the user is rodat.
   For ARM, another username or machine-specific settings, add an entry in
   `flake.nix` (examples there).
4. Log in again so the login shell picks up the new environment.

Optional:

- The numtide binary cache (prebuilt Claude Code and pi) only applies when
  the daemon allows it. Add it to `/etc/nix/nix.conf`, then restart
  `nix-daemon`:

  ```
  extra-substituters = https://cache.numtide.com
  extra-trusted-public-keys = niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
  ```

- Behind Zscaler, the system must trust `modules/zscaler/zscaler-root.crt`
  before Nix can download anything (see `modules/zscaler/home.nix`). Then set
  `zscaler.enable = true` in that machine's `homeConfigurations` entry.

## Another NixOS machine

1. Install NixOS, then copy its `/etc/nixos/hardware-configuration.nix` to
   `hosts/<hostname>/`.
2. Add `hosts/<hostname>/default.nix`:

   ```nix
   {
     imports = [
       ./hardware-configuration.nix
       ../../modules/nixos
     ];

     networking.hostName = "<hostname>";
     boot.loader.systemd-boot.enable = true;
     boot.loader.efi.canTouchEfiVariables = true;

     system.stateVersion = "26.05"; # the NixOS release first installed
   }
   ```

3. Register it in `flake.nix`: `<hostname> = mkNixos ./hosts/<hostname>;`.
4. `sudo nixos-rebuild switch --flake ~/nixos#<hostname>`, then set a
   password with `sudo passwd rodat`.

## Local Cua Space

`spaces-nixos-01` is a native aarch64 NixOS guest for Cua’s local QEMU runtime.
Its disk has an ext4 root labeled `nixos` and an EFI partition labeled
`NIXOS_EFI`. Keep the Cua-generated `CIDATA` disk attached. At boot, NixOS
reads the Space token and the SSH public key from that disk. The Cua desktop
and shell run as `rodat`. From `~/nixos`, run `rebuild` to switch the system
and the integrated Home Manager profile together.

## Per-machine setup

Logins aren't part of the config, so on each machine:

- `gh auth login --hostname github.com` (and `leadforensics.ghe.com`)
- `gcloud auth login`, for the Claude WIF token refresh (`modules/home/claude-wif.nix`)
- `gcloud auth application-default login`, so sops can decrypt `secrets/`. Do
  this before the first switch, because the switch fails if decryption does.
  Before this config has installed gcloud, run it with
  `nix shell nixpkgs#google-cloud-sdk -c gcloud auth application-default login`.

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
