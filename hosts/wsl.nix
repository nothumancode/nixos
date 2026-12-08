{ config, inputs, ... }:
let
  inherit (config.host) user;
in
{
  imports = [ inputs.nixos-wsl.nixosModules.default ];

  nixpkgs.hostPlatform = "x86_64-linux";

  wsl.enable = true;
  wsl.defaultUser = user;

  zscaler.enable = true;

  nix.settings = {
    max-jobs = 4;
    cores = 4;
  };

  home-manager.users.${user} = {
    imports = [
      ../modules/home/cns.nix
      ../modules/home/rex.nix
    ];

    programs.rex.windowsCli = "/mnt/c/Users/RodaT/AppData/Local/Superlogical/Rex/rex.exe";

    services.rex = {
      enable = true;
      extraListen = [ "http://127.0.0.1:7298" ];
      allowAnonymous = true;
    };

    services.cns = {
      port = 47382;
      environment = {
        inherit (config.environment.sessionVariables) NODE_EXTRA_CA_CERTS;
      };
    };
  };

  system.stateVersion = "26.05";
}
