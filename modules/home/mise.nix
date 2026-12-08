{
  config,
  lib,
  pkgs,
  ...
}:
let
  installerHome = "${config.xdg.stateHome}/mise-installer";
  hookFile = shell: lib.escapeShellArg "${installerHome}/.${shell}rc";
  upstreamInstaller =
    shell:
    pkgs.writeShellScript "install-mise-${shell}" ''
      set -euo pipefail
      export PATH=${
        lib.makeBinPath (
          [
            pkgs.curl
            pkgs.gawk
            pkgs.gnutar
            pkgs.gzip
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.glibc.bin ]
        )
      }:"$PATH"
      export MISE_INSTALL_PATH="$HOME/.local/bin/mise"
      ${lib.optionalString pkgs.stdenv.hostPlatform.isLinux "export MISE_INSTALL_MUSL=1"}
      export HOME=${lib.escapeShellArg installerHome}
      unset ZDOTDIR
      mkdir -p "$HOME"
      script=$(mktemp)
      trap 'rm -f "$script"' EXIT
      curl -fsSL --retry 2 https://mise.run/${shell} -o "$script"
      bash "$script"
      "$MISE_INSTALL_PATH" --version
    '';
  sourceHook = shell: ''
    if [[ -x "$HOME/.local/bin/mise" && -s ${hookFile shell} ]]; then
      source ${hookFile shell}
    fi
  '';
in
{
  home.activation.installMise = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ ! -x "$HOME/.local/bin/mise" || ! -s ${hookFile "bash"} ]]; then
      run ${upstreamInstaller "bash"}
    fi
    if [[ ! -s ${hookFile "zsh"} ]]; then
      run ${upstreamInstaller "zsh"}
    fi
  '';

  home.sessionPath = [ "$HOME/.local/bin" ];
  programs.bash.enable = true;
  programs.bash.initExtra = sourceHook "bash";
  programs.zsh.enable = true;
  programs.zsh.initContent = sourceHook "zsh";
}
