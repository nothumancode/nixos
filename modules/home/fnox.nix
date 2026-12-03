# fnox, the secrets CLI, with its shell hook: in homeManager.core, so machines
# and sandboxes both have it. It needs no secret to install; it decrypts only
# when asked, with the project's fnox.toml and a key from the environment
# (FNOX_AGE_KEY in sandboxes). Machines also get the global config and age
# (./secrets.nix). Also a package, `nix run .#fnox`, below.
let
  # Upstream's release binary: nixpkgs' fnox is months behind (pkgs/fnox).
  fnox = pkgs: pkgs.callPackage ../../pkgs/fnox/package.nix { };
in
{
  # The current fnox without Home Manager or an install: `nix run .#fnox --
  # <args>` here, `nix run github:nothumancode/nixos#fnox` anywhere, e.g. in
  # another project's dev shell. Nothing else gives a current fnox quickly:
  # nixpkgs lags and upstream's flake compiles for over ten minutes. It carries
  # no config of ours; it reads the project's fnox.toml and
  # ~/.config/fnox/config.toml as usual.
  perSystem =
    { pkgs, ... }:
    {
      packages.fnox = fnox pkgs;
    };

  flake.modules.homeManager.fnox =
    { pkgs, ... }:
    {
      programs.fnox = {
        enable = true;
        package = fnox pkgs;
        # The login shell: bash on Linux (sandboxes included), zsh on the Macs.
        enableBashIntegration = pkgs.stdenv.hostPlatform.isLinux;
        enableZshIntegration = pkgs.stdenv.hostPlatform.isDarwin;
      };
    };
}
