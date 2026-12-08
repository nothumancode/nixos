# Upstream owns the binary and the shell hooks. Its installers (mise.run/bash,
# mise.run/zsh) append their hook to a writable rc file under
# $XDG_STATE_HOME/mise-installer instead of Home Manager's store-backed
# ~/.bashrc and ~/.zshrc, which source them. Both shells get one: the login
# shell is bash on Linux and zsh on the Macs.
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
      rc = shell: lib.escapeShellArg "${installerHome}/.${shell}rc";
      # Runs upstream's installer for `shell`: it downloads ~/.local/bin/mise and
      # appends `eval "$(mise activate <shell>)"` to its rc file.
      install =
        shell:
        pkgs.writeShellScript "install-mise-${shell}" ''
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
          unset ZDOTDIR
          mkdir -p "$HOME"
          script=$(mktemp)
          trap 'rm -f "$script"' EXIT
          curl -fsSL --retry 2 https://mise.run/${shell} -o "$script"
          bash "$script"
          "$MISE_INSTALL_PATH" --version
        '';
      hook = shell: ''
        if [[ -x "$HOME/.local/bin/mise" && -s ${rc shell} ]]; then
          source ${rc shell}
        fi
      '';
    in
    {
      # Each installer also downloads the binary, so the second runs only when
      # its hook is missing (a first install, or a machine that had bash's only).
      home.activation.installMise = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [[ ! -x "$HOME/.local/bin/mise" || ! -s ${rc "bash"} ]]; then
          run ${install "bash"}
        fi
        if [[ ! -s ${rc "zsh"} ]]; then
          run ${install "zsh"}
        fi
      '';

      home.sessionPath = [ "$HOME/.local/bin" ];
      programs.bash.enable = true;
      programs.bash.initExtra = hook "bash";
      programs.zsh.enable = true;
      programs.zsh.initContent = hook "zsh";
    };
}
