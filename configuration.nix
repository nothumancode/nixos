# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

{ config, lib, pkgs, ... }:

{
  security.pki.certificateFiles = [
    ./zscaler-root.crt
  ];

  nix.settings.ssl-cert-file = "/etc/ssl/certs/ca-certificates.crt";

  # Fetchers (fetchgit, fetchurl) run inside the build sandbox with nixpkgs'
  # own CA bundle, which lacks the Zscaler root, so uncached sources fail TLS.
  # Nix mounts ssl-cert-file at this path in fixed-output sandboxes, and
  # NIX_SSL_CERT_FILE is passed through to them from the daemon's environment.
  systemd.services.nix-daemon.environment.NIX_SSL_CERT_FILE =
    "/etc/ssl/certs/ca-certificates.crt";

  # Make tools trust the system CA bundle (which includes the Zscaler root).
  # Applies to every shell and PAM session.
  environment.sessionVariables = {
    # Node/Bun ignore the system store unless pointed at it.
    NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";
    # uv uses bundled Mozilla roots unless told to use the system store.
    UV_SYSTEM_CERTS = "1";
    # gcloud uses its own bundled roots unless given a CA file.
    CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE = "/etc/ssl/certs/ca-certificates.crt";
  };

  wsl.enable = true;
  wsl.defaultUser = "rodat";

  environment.systemPackages = [
    pkgs.git
    pkgs.curl
    pkgs.gnupg
    pkgs.vim
  ];

  # nh: `nh os switch` builds as the user and only uses sudo to activate,
  # which a user-owned git checkout needs. `nh search` queries
  # search.nixos.org. "#rodat" is needed because nh otherwise looks for a
  # config named after the hostname, which is "nixos".
  programs.nh = {
    enable = true;
    flake = "/home/rodat/nixos#rodat";
  };

  # Geist Mono (matches the Neovim theme) with Nerd Font icons. This covers
  # Linux/WSLg GUI apps; Windows terminals need it installed on the Windows
  # side.
  fonts.packages = [ pkgs.nerd-fonts.geist-mono ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  nixpkgs.config.allowUnfree = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
