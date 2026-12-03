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
  binaryCaches = import ../binary-caches.nix;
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
    # Move aside files Home Manager would replace instead of failing, e.g.
    # ~/.pi/agent/settings.json written by an agent run before the first switch.
    backupFileExtension = "hm-backup";
    users.${user} = {
      imports = [ ../home ];
      home.shellAliases.rebuild = "nh os switch"; # flake path comes from NH_FLAKE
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
    # numtide's and our own nixos-rodat. Add caches in modules/binary-caches.nix,
    # not here.
    extra-substituters = lib.attrNames binaryCaches;
    extra-trusted-public-keys = lib.attrValues binaryCaches;
  };

  # Builds run inside nix-daemon.service, so its limits keep a heavy build from
  # taking the machine down with it. Past MemoryHigh the kernel throttles the
  # builds and reclaims their memory; at MemoryMax it kills a build (which then
  # fails) instead of the whole system thrashing. Percentages are of the RAM the
  # machine has (on WSL, the VM's). Evaluation, which nh runs as the user, isn't
  # counted here. How many builds run at once is per host (hosts/*).
  systemd.services.nix-daemon.serviceConfig = {
    MemoryHigh = "60%";
    MemoryMax = "75%";
  };
  # Builders give way to interactive programs when the CPU is busy.
  nix.daemonCPUSchedPolicy = "batch";

  nixpkgs.config.allowUnfree = true;
}
