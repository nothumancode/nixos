{
  config,
  inputs,
  pkgs,
  ...
}:
let
  inherit (config.host) user;
in
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./common.nix
    ./zscaler
  ];

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
    ];
  };

  home-manager.users.${user}.home.shellAliases.rebuild = "nh os switch";

  environment.systemPackages = [
    pkgs.git
    pkgs.curl
    pkgs.gnupg
  ];
  environment.defaultPackages = [
    pkgs.rsync
    pkgs.strace
  ];

  documentation.nixos.enable = false;

  systemd.services.nix-daemon.serviceConfig = {
    MemoryHigh = "60%";
    MemoryMax = "75%";
  };
  nix.daemonCPUSchedPolicy = "batch";

  virtualisation.docker.enable = true;
}
