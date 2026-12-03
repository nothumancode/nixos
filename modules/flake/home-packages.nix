# Programs from Home Manager modules as packages, so `nix run .#<name>` (or
# `nix run github:nothumancode/nixos#<name>` on any machine with Nix) runs
# them with this config and without Home Manager. perSystem gets homeConfig,
# which evaluates Home Manager with just the given modules for a placeholder
# user. Nothing is activated: a package takes the program and the files Home
# Manager would link into $HOME (config.home-files) and hands the files to the
# program in a wrapper. The packages are defined beside their modules
# (modules/home/claude.nix, pi.nix, neovim and tmux).
#
# Only programs whose config is personal and travels get a package. Not the
# rest of homeManager.core: git/gh (an identity and gh's login, wanted in the
# host's own git), direnv (a shell hook), npm (one registry line and a token),
# wit (upstream already has `nix run github:thehumanworks/wit`), the shared MCP
# servers (inside the claude package), or the shells and CLI tools. Nor
# homeManager.machine, which needs this machine's secrets, logins and services.
#
# CI builds each package (checks "package-<name>") and pushes it to the binary
# cache, so `nix run` mostly downloads. The sandbox image is left out: its own
# workflow publishes it.
{ inputs, lib, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    {
      _module.args.homeConfig =
        modules:
        (inputs.home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = modules ++ [
            {
              home.username = "nix-run";
              home.homeDirectory = "/var/empty";
              home.stateVersion = "26.05";
            }
          ];
        }).config;

      # The files Home Manager would link under `dir` in $HOME (e.g. ".claude"),
      # as a store path of their own. They're links into the store, copied as
      # links, so a package that uses them keeps only what they point to, not
      # every file of the configuration.
      _module.args.homeFilesIn =
        hm: dir:
        pkgs.runCommandLocal "home-files${lib.replaceStrings [ "/" ] [ "-" ] dir}" { } ''
          cp -r ${hm.home-files}/${dir} $out
        '';

      checks = lib.mapAttrs' (name: lib.nameValuePair "package-${name}") (
        removeAttrs config.packages [ "sandbox-image" ]
      );
    };
}
