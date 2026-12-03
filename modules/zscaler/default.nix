# Zscaler intercepts TLS on the work network and re-signs traffic with its own
# root CA. With zscaler.enable, a NixOS host trusts that root system-wide,
# including Nix's fetchers, and tools with their own CA roots are pointed at
# the system bundle.
#
# On another Linux machine behind Zscaler, set zscaler.enable in its
# homeConfigurations entry (hosts/linux) once the OS trusts the root (Home
# Manager can't change the system trust store), e.g. on Debian/Ubuntu:
#   sudo cp modules/zscaler/zscaler-root.crt /usr/local/share/ca-certificates/
#   sudo update-ca-certificates
let
  # Environment variables that point tools with their own CA roots at the
  # system bundle, which must include the Zscaler root.
  variables = caBundle: {
    # Node/Bun ignore the system store unless pointed at it.
    NODE_EXTRA_CA_CERTS = caBundle;
    # uv uses bundled Mozilla roots unless told to use the system store.
    UV_SYSTEM_CERTS = "1";
    # gcloud uses its own bundled roots unless given a CA file.
    CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE = caBundle;
  };
in
{
  flake.modules.nixos.base =
    { config, lib, ... }:
    let
      caBundle = "/etc/ssl/certs/ca-certificates.crt";
    in
    {
      options.zscaler.enable = lib.mkEnableOption "trust in the Zscaler root CA";

      config = lib.mkIf config.zscaler.enable {
        security.pki.certificateFiles = [ ./zscaler-root.crt ];

        nix.settings.ssl-cert-file = caBundle;

        # Fetchers (fetchgit, fetchurl) run inside the build sandbox with
        # nixpkgs' own CA bundle, which lacks the Zscaler root, so uncached
        # sources fail TLS. Nix mounts ssl-cert-file at this path in
        # fixed-output sandboxes, and NIX_SSL_CERT_FILE is passed through to
        # them from the daemon's environment.
        systemd.services.nix-daemon.environment.NIX_SSL_CERT_FILE = caBundle;

        # Applies to every shell and PAM session, so Home Manager doesn't need
        # to set these as well.
        environment.sessionVariables = variables caBundle;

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
    };

  # Part of homeManager.machine. On NixOS the system side above enables it.
  flake.modules.homeManager.zscaler =
    { config, lib, ... }:
    let
      cfg = config.zscaler;
    in
    {
      options.zscaler = {
        enable = lib.mkEnableOption "trust in the Zscaler root CA for user tools";

        caBundle = lib.mkOption {
          type = lib.types.str;
          default = "/etc/ssl/certs/ca-certificates.crt";
          example = "/etc/pki/tls/certs/ca-bundle.crt";
          description = ''
            The system CA bundle, which must include the Zscaler root. The default
            suits NixOS, Debian, Ubuntu and Arch; Fedora and RHEL use the example.
          '';
        };

        setSessionVariables = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = ''
            Whether to point tools at the CA bundle through home.sessionVariables.
            Off on NixOS, which sets the same variables system-wide.
          '';
        };
      };

      config = lib.mkIf (cfg.enable && cfg.setSessionVariables) {
        home.sessionVariables = variables cfg.caBundle;
      };
    };
}
