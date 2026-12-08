{ pkgs, ... }:
{
  programs.fnox = {
    enable = true;
    package = pkgs.callPackage ../../pkgs/fnox/package.nix { };
  };
}
