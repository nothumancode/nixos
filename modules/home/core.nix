# The portable part of the Home Manager config: shells, git/gh, tmux, Neovim,
# Claude Code, pi and command-line tools. It needs no secrets, background
# services, particular user, home directory or OS (Linux or macOS), so sandbox
# images use it on its own. Machines get it through ./default.nix.
#
# Keep it that way: anything that needs a login, a secret or a service belongs
# in ./default.nix instead.
{ pkgs, ... }:
{
  imports = [
    ./claude.nix
    ./direnv.nix
    ./gh.nix
    ./neovim
    ./npm.nix
    ./mcp.nix
    ./pi.nix
    ./tmux
    ./wit.nix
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
  # macOS (modules/darwin). Aliases here reach both. `rebuild` is defined per
  # platform: modules/nixos, modules/darwin and ./standalone.nix.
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
}
