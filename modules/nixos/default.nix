# Shared by every NixOS host: Nix itself, the rodat user with the Home Manager
# config from modules/home, and system-wide basics. Each host under hosts/
# imports this and adds its own hardware, boot and machine-specific settings.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  user = "rodat";
in
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ../zscaler/nixos.nix
  ];

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.${user} = {
      imports = [ ../home ];
      programs.bash.shellAliases.rebuild = "nh os switch"; # flake path comes from NH_FLAKE
    };
  };

  environment.systemPackages = [
    pkgs.git
    pkgs.curl
    pkgs.gnupg
    pkgs.vim
  ];

  # nh: `nh os switch` builds as the user and only uses sudo to activate,
  # which a user-owned git checkout needs. `nh search` queries
  # search.nixos.org. Without a "#name" suffix nh builds the configuration
  # named after the hostname.
  programs.nh = {
    enable = true;
    flake = lib.mkDefault "${config.users.users.${user}.home}/nixos";
  };

  # Docker Engine as a systemd service, with the docker CLI and its buildx and
  # compose plugins. The docker group lets rodat use it without sudo, which is
  # root-equivalent. dockerd trusts the system CA bundle, so with
  # zscaler.enable image pulls work behind Zscaler; builds that download inside
  # a container still need the root in the image.
  virtualisation.docker.enable = true;

  # Geist Mono (matches the Neovim theme) with Nerd Font icons, for Linux GUI
  # apps (including WSLg). Windows terminals need it installed on the Windows
  # side.
  fonts.packages = [ pkgs.nerd-fonts.geist-mono ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  nixpkgs.config.allowUnfree = true;
}
