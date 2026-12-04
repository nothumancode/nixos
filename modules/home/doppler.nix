# Doppler credentials stay outside Nix; use `doppler login` on the machine.
{
  flake.modules.homeManager.doppler =
    { lib, pkgs, ... }:
    {
      home.packages = [
        pkgs.doppler
        # "sg" is already the system's group-switching command on Linux.
        (pkgs.writeScriptBin "dg" ''
          #!${lib.getExe' pkgs.coreutils "env"} -S ${lib.getExe pkgs.usage} exec ${pkgs.runtimeShell}
          #USAGE arg "<secret>" help="Secret key"
          #USAGE flag "-p --project <project>" help="Override the Doppler project (DOPPLER_PROJECT)"
          #USAGE flag "-c --config <config>" help="Override the Doppler config (DOPPLER_CONFIG)"

          # Usage validates the arguments; Doppler handles flags, env and local setup.
          exec ${lib.getExe pkgs.doppler} secrets get --plain "$@"
        '')
      ];
    };
}
