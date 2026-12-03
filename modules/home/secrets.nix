{
  flake.modules.homeManager.secrets =
    { config, pkgs, ... }:
    {
      home.packages = [ pkgs.age ];

      # Link to the writable checkout, not the flake's copy in the Nix store.
      xdg.configFile."fnox/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/fnox.toml";

      programs.fnox = {
        enable = true;
        # Upstream's release binary: nixpkgs' fnox is months behind (pkgs/fnox).
        package = pkgs.callPackage ../../pkgs/fnox/package.nix { };
        enableBashIntegration = pkgs.stdenv.hostPlatform.isLinux;
        enableZshIntegration = pkgs.stdenv.hostPlatform.isDarwin;
      };
    };
}
