# Geist Mono (matches the Neovim theme) with Nerd Font icons. On NixOS it's
# for Linux GUI apps (including WSLg); Windows terminals need it installed on
# the Windows side.
let
  system =
    { pkgs, ... }:
    {
      fonts.packages = [ pkgs.nerd-fonts.geist-mono ];
    };
in
{
  flake.modules.nixos.base = system;
  flake.modules.darwin.base = system;

  flake.modules.homeManager.standalone =
    { pkgs, ... }:
    {
      fonts.fontconfig.enable = true;
      home.packages = [ pkgs.nerd-fonts.geist-mono ];
    };
}
