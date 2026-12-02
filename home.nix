{ config, pkgs, ... }:
{
  imports = [
    ./modules/home/claude.nix
    ./modules/home/claude-wif.nix
    ./modules/home/gh.nix
    ./modules/home/neovim
    ./modules/home/pi.nix
    ./modules/home/rex.nix
  ];

  home.username = "rodat";
  home.homeDirectory = "/home/rodat";

  home.packages = [
    pkgs.bat
    pkgs.eza
    pkgs.fd
    pkgs.fzf
    pkgs.google-cloud-sdk
    pkgs.jq
    pkgs.nodejs_24
    pkgs.ripgrep
  ];

  programs.home-manager.enable = true;
  
  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -la";
      gs = "git status";
      gd = "git diff";
      rebuild = "nh os switch"; # flake path comes from NH_FLAKE
    };
    profileExtra = ''
      [[ -f "$HOME/.bashrc" ]] && . "$HOME/.bashrc"
    '';
  };

  home.stateVersion = "26.05";
}
