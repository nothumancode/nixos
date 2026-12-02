---
name: sops-secrets
description: Add, change, remove or use secrets (API keys, tokens, passwords) in this NixOS/Home Manager repo, which uses sops-nix with GCP KMS. Use when a secret should become an environment variable, a config file or a service needs one, secrets aren't showing up, or a new machine needs to decrypt them.
---

# Secrets (sops-nix)

## How it works

- `secrets/env.yaml` is a sops file encrypted with GCP KMS
  (`projects/default-rodat/locations/global/keyRings/sops/cryptoKeys/sops-key`, set in
  `.sops.yaml`). Values are encrypted; key names stay readable.
- Each top-level key is an environment variable name. `modules/home/secrets.nix`
  reads the key names from the encrypted file, declares a sops-nix secret for each,
  and exports every one of them in interactive bash shells. Adding a key needs no
  Nix change.
- The `sops-nix` systemd user service decrypts on every switch and login into
  `$XDG_RUNTIME_DIR/secrets.d` (tmpfs, never on disk). Each secret is then at
  `~/.config/sops-nix/secrets/<NAME>` (mode 0400).
- Both the service and the `sops` CLI authenticate with Google Application Default
  Credentials (`~/.config/gcloud/application_default_credentials.json`).
- `sops` on PATH is a wrapper. It keeps temp files in `$XDG_RUNTIME_DIR`, and
  `sops edit` opens `nvim --clean -n`, so no plugins, formatters, LSP servers or
  undo/swap/shada files see the plaintext.

## Rules for agents

- Never print, echo, log or `cat` a decrypted value. Don't run `sops decrypt` to look
  at values. List names with `grep -E '^[^[:space:]#-][^:]*:' secrets/env.yaml | cut -d: -f1`
  (the `sops` key is metadata), and check whether a variable is set with
  `[ -n "$NAME" ] && echo set`.
- Never ask the user to paste a secret into the chat: it would be stored in the
  transcript. Give them a command to run in their own terminal (below).
- Never put a secret in a Nix expression or `builtins.readFile` a decrypted file:
  anything in a Nix string is world-readable in /nix/store and gets committed. Use
  `config.sops.secrets.<NAME>.path` or `config.sops.placeholder.<NAME>` instead.
- Don't edit the encrypted files as text. The MAC check fails and sops refuses
  to decrypt them.
- Applying changes needs a rebuild (`rebuild`, which is `nh os switch` on NixOS
  and `nh home switch` elsewhere), then a new shell (`exec bash`).

## Add or change an environment variable

Names must be valid variable names (`[A-Za-z_][A-Za-z0-9_]*`). Evaluation fails
otherwise.

The user runs one of these from `~/nixos`:

```sh
# Edit in an editor (Neovim without plugins, on tmpfs)
sops edit secrets/env.yaml

# Or set one value without an editor or a visible echo
read -rsp 'Value: ' v && printf %s "$v" | jq -Rs . | sops set --value-stdin secrets/env.yaml '["NAME"]'; unset v
```

`sops set` takes JSON, so `jq -Rs .` turns the raw value into a JSON string. To
move a value from an existing file without printing it, pipe the file instead:
`jq -Rs 'rtrimstr("\n")' < file | sops set --value-stdin secrets/env.yaml '["NAME"]'`.

Then `rebuild` and open a new shell.

## Remove or rename

```sh
sops unset secrets/env.yaml '["NAME"]'
```

To rename, set the new name and then unset the old one. Rebuild afterwards.

## Use a secret outside the shell

Everything in `env.yaml` reaches every process started from a shell, including
coding agents. If only one program needs a secret, prefer one of these approaches,
written in a Home Manager module:

- **Config file with a secret in it**: render it with a template. It's written
  to `~/.config/sops-nix/secrets/rendered/<name>` (mode 0400). Point the program
  at `config.sops.templates."<name>".path`, or link it with
  `home.file."<target>".source = config.lib.file.mkOutOfStoreSymlink config.sops.templates."<name>".path;`.

  ```nix
  sops.templates."app.toml".content = ''
    token = "${config.sops.placeholder.NAME}"
  '';
  ```

- **systemd user service**: use a template as an EnvironmentFile, and start the
  service after decryption.

  ```nix
  sops.templates."app.env".content = "NAME=${config.sops.placeholder.NAME}\n";
  systemd.user.services.app = {
    Unit.After = [ "sops-nix.service" ];
    Unit.Wants = [ "sops-nix.service" ];
    Service.EnvironmentFile = config.sops.templates."app.env".path;
  };
  ```

- **Program that reads a token from a file**: pass `config.sops.secrets.NAME.path`.

## Secrets that aren't environment variables

Don't put SSH keys, certificates, or secrets with non-variable names in
`env.yaml`, because every key in it is exported. Use another file in `secrets/`
instead (`.sops.yaml` covers the whole directory):

```sh
sops edit secrets/files.yaml   # creates it, encrypted with the same KMS key
```

```nix
sops.secrets.deploy-key = {
  sopsFile = ../../secrets/files.yaml;
  key = "deploy-key";                 # defaults to the attribute name
  path = "${config.home.homeDirectory}/.ssh/deploy_key";  # optional
};
```

## Troubleshooting

- Variable missing in a new shell: check `ls ~/.config/sops-nix/secrets/`, then
  `systemctl --user status sops-nix` and `journalctl --user -u sops-nix -n 20`.
  After fixing the cause, run `systemctl --user restart sops-nix` and open a new shell.
- KMS errors (`PermissionDenied`, `could not find default credentials`,
  `invalid_grant`): run `gcloud auth application-default login`. The account needs
  `roles/cloudkms.cryptoKeyEncrypterDecrypter` on the key. Decryption needs network
  access to KMS; when offline at login, the variables stay unset until the service
  is restarted.

## New machine

Clone to `~/nixos`, then:

1. `gcloud auth login`
2. `gcloud auth application-default login`
3. Switch (see `README.md`)

## Changing keys

Edit `.sops.yaml`, then re-encrypt every file with `sops updatekeys secrets/<file>.yaml`.
To add an age key, for example for offline decryption, add its public key to
`.sops.yaml`, run `updatekeys`, and in `modules/home/secrets.nix` set
`sops.age.keyFile` to the private key's path instead of `/dev/null`.
