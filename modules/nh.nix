# nh, and `rebuild`, which applies the config with it: `nh os switch` on
# NixOS, `nh darwin switch` on the Macs, `nh home switch` elsewhere. nh builds
# as the user and only uses sudo to activate, which a user-owned git checkout
# needs; `nh search` queries search.nixos.org. The flake path comes from
# NH_FLAKE. Without a "#name" suffix nh builds the configuration named after
# the hostname, so hosts whose configuration has another name set
# programs.nh.flake (hosts/).
#
# Every week `nh clean` deletes old generations (keeping the last 5 and those
# of the last 14 days), collects garbage and hard-links identical files. GC
# roots (result links, direnv's dev shells, lazy installs in
# ~/.local/state/lazy) are left alone, so nothing in use is deleted.
let
  clean = [
    "--keep"
    "5"
    "--keep-since"
    "14d"
    "--no-gcroots"
    "--optimise"
  ];

  # NixOS and nix-darwin alike. config.user is the system's (modules/user.nix).
  system =
    switch:
    { config, lib, ... }:
    {
      programs.nh = {
        enable = true;
        flake = lib.mkDefault "${config.users.users.${config.user}.home}/nixos";
        clean = {
          enable = true;
          extraArgs = lib.concatStringsSep " " clean;
        };
      };
      home-manager.users.${config.user}.home.shellAliases.rebuild = switch;
    };
in
{
  flake.modules.nixos.base = system "nh os switch";
  flake.modules.darwin.base = system "nh darwin switch";

  # `nh home switch` builds homeConfigurations."<user>@<hostname>", falling
  # back to homeConfigurations.<user>.
  flake.modules.homeManager.standalone =
    { config, ... }:
    {
      # Only this user's generations: the system's belong to the distribution.
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/nixos";
        clean = {
          enable = true;
          extraArgs = clean;
        };
      };
      home.shellAliases.rebuild = "nh home switch";
    };
}
