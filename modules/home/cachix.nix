{
  config,
  lib,
  pkgs,
  ...
}:
let
  cache = "nixos-rodat";
  fnox = lib.getExe config.programs.fnox.package;
  globalFnoxConfig = "${config.xdg.configHome}/fnox/config.toml";

  cache-push = pkgs.writeShellApplication {
    name = "cache-push";
    runtimeInputs = [ pkgs.cachix ];
    text = ''
      if [[ -z "''${CACHIX_AUTH_TOKEN:-}" ]]; then
        CACHIX_AUTH_TOKEN="$(${fnox} --config ${lib.escapeShellArg globalFnoxConfig} --if-missing error get CACHIX_AUTH_TOKEN)"
        export CACHIX_AUTH_TOKEN
      fi

      (( $# )) || set -- /run/current-system

      exec cachix push ${cache} "$@"
    '';
  };
in
{
  imports = [ ./fnox.nix ];

  home.packages = [
    pkgs.cachix
    cache-push
  ];
}
