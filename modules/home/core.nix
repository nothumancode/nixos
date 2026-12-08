# The portable part of the Home Manager config (homeManager.core): shells,
# git/gh, tmux, Neovim, Claude Code, Codex, pi, fnox, dotenvx,
# relate and command-line tools.
# It needs no secrets, background services, particular user, home directory or
# OS (Linux or macOS), so sandbox images use it on its own. Machines get it
# through homeManager.machine (./machine.nix).
#
# Keep it that way: anything that needs a login, a secret or a service belongs
# in ./machine.nix instead.
{ config, inputs, ... }:
{
  flake.modules.homeManager.core =
    { pkgs, ... }:
    let
      lazy = import ./_lazy.nix {
        inherit pkgs;
        inherit (inputs) nixpkgs;
      };
    in
    {
      imports = with config.flake.modules.homeManager; [
        claude
        codex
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
        # Neovim already carries these two, so here they cost nothing.
        pkgs.python3
        pkgs.uv
        pkgs.wget
        pkgs.zip
        pkgs.unzip
        (lazy "bun") # ~140 MB, and seldom used
        (lazy "devenv")
      ];

      # Home Manager's own man page, home-configuration.nix(5), is rendered from
      # every option of every module: off, it no longer evaluates and builds on
      # each switch (faster, and less memory), and the sandbox image is smaller.
      # Option docs: https://home-manager-options.extranix.com or nixd in Neovim.
      manual.manpages.enable = false;

      # File manager, as `y` (cd to where you quit). nixpkgs' yazi brings
      # ffmpeg, ImageMagick, poppler and 7-Zip for previews: 540 MB, here and
      # in the sandbox image. Text, code and directory previews need none of
      # them; ~100 MB without.
      programs.yazi = {
        enable = true;
        package = pkgs.yazi.override {
          optionalDeps = [
            pkgs.fd
            pkgs.fzf
            pkgs.jq
            pkgs.ripgrep
          ];
        };
        shellWrapperName = "y";
      };

      # fzf's keys in both shells: Ctrl+R searches history, Ctrl+T inserts a
      # file, Alt+C cds into a directory. fd lists files (hidden ones too, not
      # .git), and the colours are Neovim's Geist.
      programs.fzf = {
        enable = true;
        defaultCommand = "fd --type f --hidden --exclude .git";
        fileWidget.command = "fd --type f --hidden --exclude .git";
        changeDirWidget.command = "fd --type d --hidden --exclude .git";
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

      # Both shells are configured; the login shell is bash on Linux and zsh on
      # macOS (modules/base.nix). Aliases here reach both. `rebuild` is defined
      # per platform in modules/nh.nix.
      home.shellAliases = {
        ll = "ls -la";
        gs = "git status";
        gd = "git diff";
      };
      # Home Manager's ~/.bash_profile already sources ~/.profile and then
      # ~/.bashrc, so login shells must not source ~/.bashrc again (that ran
      # every hook, fnox, direnv, mise, twice).
      programs.bash = {
        enable = true;
        historyControl = [
          "ignoreboth"
          "erasedups"
        ];
      };
      programs.zsh.enable = true;

      home.stateVersion = "26.05";
    };
}
