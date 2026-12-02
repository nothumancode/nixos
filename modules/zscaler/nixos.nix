# Zscaler intercepts TLS on the work network and re-signs traffic with its own
# root CA. This makes the whole system trust that root, including Nix's
# fetchers, and enables the Home Manager side (home.nix).
{ config, lib, ... }:
let
  caBundle = "/etc/ssl/certs/ca-certificates.crt";
in
{
  options.zscaler.enable = lib.mkEnableOption "trust in the Zscaler root CA";

  config = lib.mkIf config.zscaler.enable {
    security.pki.certificateFiles = [ ./zscaler-root.crt ];

    nix.settings.ssl-cert-file = caBundle;

    # Fetchers (fetchgit, fetchurl) run inside the build sandbox with nixpkgs'
    # own CA bundle, which lacks the Zscaler root, so uncached sources fail TLS.
    # Nix mounts ssl-cert-file at this path in fixed-output sandboxes, and
    # NIX_SSL_CERT_FILE is passed through to them from the daemon's environment.
    systemd.services.nix-daemon.environment.NIX_SSL_CERT_FILE = caBundle;

    # Make tools trust the system CA bundle (which includes the Zscaler root).
    # Applies to every shell and PAM session, so Home Manager doesn't need to
    # set these as well.
    environment.sessionVariables = import ./variables.nix caBundle;

    home-manager.sharedModules = [
      {
        zscaler = {
          enable = true;
          inherit caBundle;
          setSessionVariables = false;
        };
      }
    ];
  };
}
