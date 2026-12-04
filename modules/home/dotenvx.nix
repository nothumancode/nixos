# dotenvx (https://dotenvx.com): encrypted .env files, decrypted into a
# command's environment by `dotenvx run -- <command>`, with the private keys
# in .env.keys, Armor (on dotenvx's servers) or 1Password. The CLI is upstream's
# 3.0 release candidate (pkgs/dotenvx) with Armor, 1Password and protect and
# without telemetry, as `dotenvx install --add armor,1password,protect
# --remove telemetry` makes it, plus its `dx` alias. 1Password goes through its
# CLI, op (modules/1password.nix).
# Also a package, `nix run .#dotenvx`, below.
#
# In homeManager.core, like fnox: it needs no secret to install; it decrypts
# with keys from .env.keys, DOTENV_PRIVATE_KEY*, Armor or 1Password, when asked.
let
  dotenvx = pkgs: pkgs.callPackage ../../pkgs/dotenvx/package.nix { };
in
{
  # The release candidate without Home Manager or an install: `nix run
  # .#dotenvx -- <args>` here, `nix run github:nothumancode/nixos#dotenvx`
  # anywhere. It has no config of ours: an Armor login and device key live in
  # ~/.config/dotenvx.
  perSystem =
    { pkgs, ... }:
    {
      packages.dotenvx = dotenvx pkgs;
    };

  flake.modules.homeManager.dotenvx =
    { pkgs, ... }:
    {
      home.packages = [ (dotenvx pkgs) ];
    };
}
