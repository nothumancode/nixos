# Home Manager on Linux machines that don't run NixOS (homeConfigurations in
# flake.nix). Covers what NixOS hosts get from modules/nixos instead.
{ config, pkgs, ... }:
{
  # Fit in with the distribution: XDG_DATA_DIRS (desktop entries, icons),
  # terminfo and locale paths for Nix programs.
  targets.genericLinux.enable = true;
  # GPU drivers are only for graphical Nix programs, which this config doesn't
  # install. Left on, every switch asks for a sudo setup step.
  targets.genericLinux.gpu.enable = false;

  # Writes ~/.config/nix/nix.conf. The package only validates the file; the
  # distribution's Nix install keeps running the daemon.
  #
  # Binary caches don't belong here: the daemon ignores substituters from users
  # it doesn't trust. They go in /etc/nix/nix.conf instead, from
  # modules/binary-caches.nix (machine-setup skill, binary-caches).
  nix = {
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  # `nh home switch` builds homeConfigurations."<user>@<hostname>", falling
  # back to homeConfigurations.<user>.
  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/nixos";
  };
  programs.bash.shellAliases.rebuild = "nh home switch";

  # Geist Mono (matches the Neovim theme) with Nerd Font icons.
  fonts.fontconfig.enable = true;
  home.packages = [ pkgs.nerd-fonts.geist-mono ];
}
