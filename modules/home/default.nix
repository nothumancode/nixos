# Home Manager config shared by every machine. NixOS hosts load it through
# modules/nixos; other Linux machines through homeConfigurations in flake.nix,
# together with ./standalone.nix. The username and home directory come from
# those entry points.
{ pkgs, ... }:
{
  imports = [
    ./cachix.nix
    ./claude.nix
    ./claude-wif.nix
    ./cns.nix
    ./direnv.nix
    ./gh.nix
    ./neovim
    ./npm.nix
    ./pi.nix
    ./rex.nix
    ./secrets.nix
    ./tmux
    ./wit.nix
    ../zscaler/home.nix
  ];

  home.packages = [
    pkgs.bat
    pkgs.eza
    pkgs.fd
    pkgs.fzf
    pkgs.google-cloud-sdk
    pkgs.jq
    pkgs.ripgrep
  ];

  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    # `rebuild` is defined per platform: modules/nixos and ./standalone.nix.
    shellAliases = {
      ll = "ls -la";
      gs = "git status";
      gd = "git diff";
    };
    profileExtra = ''
      [[ -f "$HOME/.bashrc" ]] && . "$HOME/.bashrc"
    '';
  };

  home.stateVersion = "26.05";
}
