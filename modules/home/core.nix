# The portable part of the Home Manager config (homeManager.core): shells,
# git/gh, tmux, Neovim, Claude Code, Codex, pi, agent-browser, fnox, dotenvx,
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
        agent-browser # browser automation for agents, on Obscura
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

      # Its skill, for Claude Code, Codex and pi (./agent-browser.nix).
      programs.agent-browser.enableSkillsIntegration = true;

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
        # Installed on first use (./_lazy.nix): its closure is ~700 MB. No
        # `mise activate` hook, which would run it at every prompt: use
        # `mise exec`/`mise run`, or activate it by hand where wanted.
        (lazy "mise")
        (lazy "bun") # ~140 MB, and seldom used
        (lazy "devenv")
      ];
      # Its version comes from nixpkgs, so its "new version available" warning
      # has nothing to act on.
      home.sessionVariables.MISE_DISABLE_UPDATE_WARNING = "1";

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
