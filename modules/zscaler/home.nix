# Home Manager side of the Zscaler setup. On NixOS, nixos.nix enables this.
# On another Linux machine behind Zscaler, enable it in that machine's
# homeConfigurations entry once the OS trusts the root (Home Manager can't
# change the system trust store), e.g. on Debian/Ubuntu:
#   sudo cp modules/zscaler/zscaler-root.crt /usr/local/share/ca-certificates/
#   sudo update-ca-certificates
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
    home.sessionVariables = import ./variables.nix cfg.caBundle;
  };
}
