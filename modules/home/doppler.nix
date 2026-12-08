{ lib, pkgs, ... }:
{
  home.packages = [
    pkgs.doppler
    (pkgs.writeScriptBin "dg" ''
      #!${lib.getExe' pkgs.coreutils "env"} -S ${lib.getExe pkgs.usage} exec ${pkgs.runtimeShell}
      #USAGE arg "<secret>" help="Secret key"
      #USAGE flag "-p --project <project>" help="Override the Doppler project (DOPPLER_PROJECT)"
      #USAGE flag "-c --config <config>" help="Override the Doppler config (DOPPLER_CONFIG)"

      exec ${lib.getExe pkgs.doppler} secrets get --plain "$@"
    '')
  ];
}
