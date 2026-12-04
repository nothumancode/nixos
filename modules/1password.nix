# The 1Password CLI, op, which dotenvx's 1password commands call to keep
# private keys in 1Password (modules/home/dotenvx.nix). It signs in through the
# 1Password app (Touch ID, Windows Hello, system authentication) once
# Settings > Developer > "Integrate with 1Password CLI" is on there, or with
# `op account add` without the app.
#
# Not in homeManager.core: it needs a login, so sandboxes don't get it.
{
  # On NixOS-WSL, op is Windows' op.exe, run through WSL interop: the 1Password
  # app is on Windows, and the Linux op can't reach it, so it would need a
  # separate sign-in. On other NixOS hosts, NixOS's own module: op as a setgid
  # wrapper, which the Linux app requires before it lets op in.
  flake.modules.nixos.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      wsl = config.wsl.enable or false;
      mnt = config.wsl.wslConf.automount.root or "/mnt";
      op = pkgs.writeShellApplication {
        name = "op";
        text = ''
          # Windows' 1Password CLI: on the Windows PATH, or where winget or
          # 1Password's installer puts it.
          exe=""
          for candidate in "$(command -v op.exe || true)" \
            ${mnt}/c/Users/*/AppData/Local/Microsoft/WinGet/Links/op.exe \
            "${mnt}/c/Program Files/WinGet/Links/op.exe" \
            "${mnt}/c/Program Files/1Password CLI/op.exe"; do
            if [[ -n $candidate && -x $candidate ]]; then
              exe=$candidate
              break
            fi
          done
          if [[ -z $exe ]]; then
            echo "op: Windows' 1Password CLI (op.exe) isn't installed; on Windows: winget install AgileBits.1Password.CLI" >&2
            exit 127
          fi

          # Windows programs see only the variables WSLENV names: pass op's
          # own (OP_ACCOUNT, OP_SERVICE_ACCOUNT_TOKEN, ...).
          for name in "''${!OP_@}"; do
            WSLENV="''${WSLENV:+$WSLENV:}$name"
          done
          export WSLENV

          exec "$exe" "$@"
        '';
      };
    in
    lib.mkMerge [
      (lib.mkIf wsl { environment.systemPackages = [ op ]; })
      (lib.mkIf (!wsl) { programs._1password.enable = true; })
    ];

  # On the Macs, nix-darwin's module copies op to /usr/local/bin/op, the only
  # place the 1Password app accepts it from.
  flake.modules.darwin.base.programs._1password.enable = true;

  # Other Linux: nixpkgs' op. Without NixOS's setgid wrapper the 1Password app
  # won't let it in, so it signs in on its own (`op account add`).
  flake.modules.homeManager.standalone =
    { pkgs, ... }:
    {
      home.packages = [ pkgs._1password-cli ];
    };
}
