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
        pkgs.yazi # TODO: would benefit from plugins
        pkgs.zip
        pkgs.unzip
        (lazy "bun") # ~140 MB, and seldom used
        (lazy "devenv")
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
