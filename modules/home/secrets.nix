# This machine's secrets: fnox's global config (~/nixos/fnox.toml, encrypted
# values) and age. fnox itself is in homeManager.core (./fnox.nix).
{
  flake.modules.homeManager.secrets =
    { config, pkgs, ... }:
    {
      home.packages = [ pkgs.age ];

      # Link to the writable checkout, not the flake's copy in the Nix store.
      xdg.configFile."fnox/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/fnox.toml";
    };
}
