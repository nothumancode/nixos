# Cachix: push builds to nixos-rodat.cachix.org, our public cache, which every
# machine also pulls from (modules/binary-caches). The cache signs uploads
# with its own Cachix-managed key, so pushing only needs the auth token,
# CACHIX_AUTH_TOKEN in secrets/env.yaml.
#
#   cache-push            the running NixOS system, or else the current Home
#                         Manager generation, with its runtime closure
#   cache-push ./result   any store paths, with their runtime closures
#   cachix ...            the CLI itself (the token is set in interactive shells)
#
# Run `cache-push` after every `rebuild`. It only uploads paths that are in
# neither this cache nor cache.nixos.org (the cache's upstream), so it's quick
# when little changed. Everything else in the closure is uploaded, including
# generated config files and unfree packages such as Claude Code, and anyone
# with a path's hash can download it.
{
  flake.modules.homeManager.cachix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cache = "nixos-rodat";
      token = lib.escapeShellArg config.sops.secrets.CACHIX_AUTH_TOKEN.path;

      cache-push = pkgs.writeShellApplication {
        name = "cache-push";
        runtimeInputs = [ pkgs.cachix ];
        text = ''
          # secrets.nix exports the token only in interactive shells.
          if [[ -z "''${CACHIX_AUTH_TOKEN:-}" && -r ${token} ]]; then
            CACHIX_AUTH_TOKEN="$(<${token})"
            export CACHIX_AUTH_TOKEN
          fi
          if [[ -z "''${CACHIX_AUTH_TOKEN:-}" ]]; then
            echo "cache-push: no CACHIX_AUTH_TOKEN: sops-nix hasn't decrypted it (machine-setup skill, sops-nix)" >&2
            exit 1
          fi

          if (( $# == 0 )); then
            if [[ -e /run/current-system ]]; then
              set -- /run/current-system
            else
              set -- ${lib.escapeShellArg config.xdg.stateHome}/home-manager/gcroots/current-home
            fi
          fi

          exec cachix push ${cache} "$@"
        '';
      };
    in
    {
      home.packages = [
        pkgs.cachix
        cache-push
      ];
    };
}
