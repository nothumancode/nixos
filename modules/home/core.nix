# The portable part of the Home Manager config (homeManager.core): shells,
# git/gh, tmux, Neovim, Claude Code, pi, fnox, dotenvx, relate and command-line
# tools.
# It needs no secrets, background services, particular user, home directory or
# OS (Linux or macOS), so sandbox images use it on its own. Machines get it
# through homeManager.machine (./machine.nix).
#
# Keep it that way: anything that needs a login, a secret or a service belongs
# in ./machine.nix instead.
{ config, ... }:
{
  flake.modules.homeManager.core =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.homeManager; [
        claude
        direnv
        dotenvx
        fnox
        gh
        neovim
        npm
        mcp
        pi
        relate # agents read and write the repo's knowledge graph (.brain) with it
        tmux
        wit
      ];

      home.packages = [
        pkgs.bat
        pkgs.eza
        pkgs.fd
        pkgs.fzf
        pkgs.jq
        pkgs.ripgrep
        pkgs.yazi # TODO: would benefit from plugins
        pkgs.zip
        pkgs.unzip
      ];

      programs.home-manager.enable = true;

      # Both shells are configured; the login shell is bash on Linux and zsh on
      # macOS (modules/base.nix). Aliases here reach both. `rebuild` is defined
      # per platform in modules/nh.nix.
      home.shellAliases = {
        ll = "ls -la";
        gs = "git status";
        gd = "git diff";
      };
      programs.bash = {
        enable = true;
        profileExtra = ''
          [[ -f "$HOME/.bashrc" ]] && . "$HOME/.bashrc"
        '';
      };
      programs.zsh.enable = true;

      home.stateVersion = "26.05";
    };
}
