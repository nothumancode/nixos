# Upstream owns the binary and the Bash hook. Give its installer a writable
# .bashrc without letting it edit Home Manager's store-backed ~/.bashrc.
{ config, ... }:
{
  flake.modules.flake.mise = {
    flake.modules.homeManager.mise = config.flake.modules.homeManager.mise;
  };
  flake.flakeModules.mise = config.flake.modules.flake.mise;
  flake.homeManagerModules.mise = config.flake.modules.homeManager.mise;

  flake.modules.homeManager.mise =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      installerHome = "${config.xdg.stateHome}/mise-installer";
      bashrc = lib.escapeShellArg "${installerHome}/.bashrc";
      install = pkgs.writeShellScript "install-mise" ''
        set -euo pipefail
        # Home Manager's activation PATH already provides sh, coreutils and grep.
        export PATH=${
          lib.makeBinPath (
            [
              pkgs.curl
              pkgs.gawk
              pkgs.gnutar
              pkgs.gzip
            ]
            ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.glibc.bin ] # ldd for musl detection
          )
        }:"$PATH"
        export MISE_INSTALL_PATH="$HOME/.local/bin/mise"
        ${lib.optionalString pkgs.stdenv.hostPlatform.isLinux "export MISE_INSTALL_MUSL=1"}
        export HOME=${lib.escapeShellArg installerHome}
        mkdir -p "$HOME"
        script=$(mktemp)
        trap 'rm -f "$script"' EXIT
        curl -fsSL --retry 2 https://mise.run/bash -o "$script"
        bash "$script"
        "$MISE_INSTALL_PATH" --version
      '';
    in
    {
      home.activation.installMise = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [[ ! -x "$HOME/.local/bin/mise" || ! -s ${bashrc} ]]; then
          run ${install}
        fi
      '';

      home.sessionPath = [ "$HOME/.local/bin" ];
      programs.bash.enable = true;
      programs.bash.initExtra = ''
        if [[ -x "$HOME/.local/bin/mise" && -s ${bashrc} ]]; then
          source ${bashrc}
        fi
      '';
    };
}
