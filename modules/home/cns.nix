# cns (github:thehumanworks/capnshell): shells, commands and files on paired
# devices. The upstream Home Manager module installs `cns` and runs this user's
# daemon as the systemd user service cns.service (a launchd agent on macOS), the
# one `cns up --install` would write, so don't run `cns up --install`. Pair with
# `cns pair`; identity, pairings and grants live in ~/.cns, outside this config.
# `cns doctor` checks the setup.
{ inputs, ... }:
{
  flake.modules.homeManager.cns =
    {
      config,
      lib,
      ...
    }:
    {
      imports = [ inputs.capnshell.homeModules.default ];

      services.cns.enable = true;

      # The daemon (Bun) registers with its relay over TLS. User services don't
      # reliably get the session variables from modules/zscaler, and the module only
      # copies them from home.sessionVariables, which NixOS hosts leave unset.
      services.cns.environment = lib.mkIf config.zscaler.enable {
        NODE_EXTRA_CA_CERTS = config.zscaler.caBundle;
      };
    };
}
