{ inputs, pkgs, ... }:
let
  listFiles = "fd --type f --hidden --exclude .git";
  listDirectories = "fd --type d --hidden --exclude .git";
in
{
  imports = [
    ./claude.nix
    ./codex.nix
    ./fnox.nix
    ./gh.nix
    ./neovim
    ./npm.nix
    ./pi.nix
    ./relate.nix
    inputs.wit.homeManagerModules.default
  ];

  home.packages = [
    pkgs.fd
    pkgs.jq
    pkgs.ripgrep
    pkgs.python3
    pkgs.wget
    pkgs.zip
    pkgs.unzip
  ];

  programs.wit.enable = true;

  programs.uv = {
    enable = true;
    settings.python-downloads = "never";
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };
  programs.git.ignores = [ ".direnv/" ];

  programs.fzf = {
    enable = true;
    defaultCommand = listFiles;
    fileWidget.command = listFiles;
    changeDirWidget.command = listDirectories;
    colors = {
      "bg+" = "#222222";
      fg = "#a1a1a1";
      "fg+" = "#ededed";
      hl = "#52a8ff";
      "hl+" = "#52a8ff";
      prompt = "#52a8ff";
      pointer = "#f75f8f";
      marker = "#f75f8f";
      info = "#6e6e6e";
      header = "#6e6e6e";
      border = "#2e2e2e";
    };
  };

  home.shellAliases = {
    ll = "ls -la";
    gs = "git status";
    gd = "git diff";
  };
  programs.bash = {
    enable = true;
    historyControl = [
      "ignoreboth"
      "erasedups"
    ];
  };
  programs.zsh.enable = true;

  manual.manpages.enable = false;

  home.stateVersion = "26.05";
}
