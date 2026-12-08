{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.host) user configName;
  checkout = "${config.users.users.${user}.home}/nixos";
  binaryCaches = import ./caches.nix;
in
{
  options.host = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "rodat";
      description = "The account that owns the ~/nixos checkout and gets the Home Manager config.";
    };
    configName = lib.mkOption {
      type = lib.types.str;
      description = "This machine's name under nixosConfigurations or darwinConfigurations; flake.nix sets it.";
    };
  };

  config = {
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      warn-dirty = false;
      extra-substituters = lib.attrNames binaryCaches;
      extra-trusted-public-keys = lib.attrValues binaryCaches;
    };
    nixpkgs.config.allowUnfree = true;

    programs.nh = {
      enable = true;
      flake = "${checkout}#${configName}";
      clean = {
        enable = true;
        extraArgs = "--keep 5 --keep-since 14d --no-gcroots --optimise";
      };
    };

    fonts.packages = [ pkgs.nerd-fonts.geist-mono ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-backup";
      extraSpecialArgs = { inherit inputs; };
      users.${user}.imports = [ ./home/machine.nix ];
    };
  };
}
