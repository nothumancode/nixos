# Home Manager on Linux machines that don't run NixOS (homeConfigurations in
# hosts/linux), as homeManager.standalone: what NixOS hosts get from nixos.base
# instead. Nix's user settings (modules/nix.nix), nh and `rebuild`
# (modules/nh.nix) and fonts (modules/fonts.nix) add to it too.
{
  flake.modules.homeManager.standalone = {
    # Fit in with the distribution: XDG_DATA_DIRS (desktop entries, icons),
    # terminfo and locale paths for Nix programs.
    targets.genericLinux.enable = true;
    # GPU drivers are only for graphical Nix programs, which this config doesn't
    # install. Left on, every switch asks for a sudo setup step.
    targets.genericLinux.gpu.enable = false;

    # The `home-manager` CLI (generations, news, a switch without nh). NixOS
    # and the Macs apply Home Manager through the system, where it has no use.
    programs.home-manager.enable = true;
  };
}
