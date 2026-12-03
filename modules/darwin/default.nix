# Shared by every macOS machine (nix-darwin): Nix itself, the rodat user with
# the Home Manager config from modules/home, nh and fonts. Each host under
# hosts/ imports this and adds what's specific to that machine. The macOS
# counterpart of modules/nixos.
#
# nix-darwin manages the Nix daemon and /etc/nix/nix.conf (nix.enable), so the
# Macs run the Nix from the official installer, not Determinate Nix.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  user = "rodat";
  binaryCaches = import ../binary-caches.nix;
in
{
  imports = [ inputs.home-manager.darwinModules.home-manager ];

  # The user whose defaults and Home Manager config this applies.
  system.primaryUser = user;
  users.users.${user}.home = "/Users/${user}";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    # As in modules/nixos: move aside files Home Manager would replace.
    backupFileExtension = "hm-backup";
    users.${user} = {
      imports = [ ../home ];
      home.shellAliases.rebuild = "nh darwin switch"; # flake path comes from NH_FLAKE
    };
  };

  # zsh is the login shell (the macOS default, /bin/zsh). nix-darwin's
  # /etc/zshrc puts Nix on PATH; Home Manager writes ~/.zshrc.
  programs.zsh.enable = true;

  # nh: `nh darwin switch` builds as the user and only uses sudo to activate.
  # Without a "#name" suffix nh builds the configuration named after the
  # hostname, so each host sets it.
  programs.nh = {
    enable = true;
    flake = lib.mkDefault "${config.users.users.${user}.home}/nixos";
  };

  # Geist Mono (matches the Neovim theme) with Nerd Font icons.
  fonts.packages = [ pkgs.nerd-fonts.geist-mono ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # numtide's and our own nixos-rodat. Add caches in modules/binary-caches.nix,
    # not here.
    extra-substituters = lib.attrNames binaryCaches;
    extra-trusted-public-keys = lib.attrValues binaryCaches;
  };
  nixpkgs.config.allowUnfree = true;

  # nix-darwin's equivalent of NixOS's stateVersion: leave it at the value of
  # the first install.
  system.stateVersion = 6;
}
