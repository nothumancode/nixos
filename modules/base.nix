# The profiles every host starts from: nixos.base for NixOS hosts (hosts/wsl,
# hosts/beelink) and darwin.base for the Macs (hosts/studio, hosts/mini).
# Features add their part to them: the user with Home Manager (user.nix), Nix (nix.nix,
# binary-caches/), nh, fonts, Docker, Zscaler and FUSE (home/mcpfs.nix);
# `grep -r nixos.base` finds them all. What's here is the rest.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.git
        pkgs.curl
        pkgs.gnupg
        # No vim: every user has Neovim (homeManager.core), and root keeps
        # NixOS's default editor, nano.
      ];

      # The NixOS manual and configuration.nix(5) are rendered from every
      # option of every module, this flake's included, so each switch spent
      # evaluation time and memory rebuilding them. Options are on
      # search.nixos.org (`nh search`) and in Neovim through nixd.
      documentation.nixos.enable = false;
    };

  flake.modules.darwin.base = {
    # zsh is the login shell (the macOS default, /bin/zsh). nix-darwin's
    # /etc/zshrc puts Nix on PATH; Home Manager writes ~/.zshrc.
    programs.zsh.enable = true;

    # nix-darwin's equivalent of NixOS's stateVersion: leave it at the value of
    # the first install.
    system.stateVersion = 6;
  };
}
