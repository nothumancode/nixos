{ config, lib, ... }:
let
  caBundle = "/etc/ssl/certs/ca-certificates.crt";
in
{
  options.zscaler.enable = lib.mkEnableOption "trust in the Zscaler root CA";

  config = lib.mkIf config.zscaler.enable {
    security.pki.certificateFiles = [ ./zscaler-root.crt ];

    nix.settings.ssl-cert-file = caBundle;

    systemd.services.nix-daemon.environment.NIX_SSL_CERT_FILE = caBundle;

    environment.sessionVariables = {
      SSL_CERT_FILE = caBundle;
      REQUESTS_CA_BUNDLE = caBundle;
      NODE_EXTRA_CA_CERTS = caBundle;
      UV_SYSTEM_CERTS = "1";
      CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE = caBundle;
    };
  };
}
