{
  description = "example: development environment";

  inputs = {
    # nixpkgs-unstable from the channel's tarball: updated once Hydra has built
    # it, served from the NixOS CDN, and fetched without GitHub's rate limits.
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    # perSystem below: the outputs written once for every system.
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        { config, pkgs, ... }:
        {
          # The project's commands: each one a script with its own tools,
          # which shellcheck checks when it builds. They're on PATH in the dev
          # shell, and `nix run .#<name>` runs one from anywhere.
          packages.hello = pkgs.writeShellApplication {
            name = "hello";
            runtimeInputs = [ pkgs.coreutils ];
            text = ''
              echo "Hello from $(basename "$PWD")"
            '';
          };

          devShells.default = pkgs.mkShellNoCC {
            # The tools the project needs, and its commands.
            packages = [
            ]
            ++ builtins.attrValues config.packages;

            # Environment variables, e.g. DATABASE_URL = "postgres:///example";
            env = { };

            # Runs each time the shell starts: keep it quick, quiet and safe to repeat.
            shellHook = "";
          };

          # Builds every command (and so checks it) and the dev shell's tools.
          checks = config.packages // {
            devShell = config.devShells.default;
          };

          # `nix fmt` formats every .nix file.
          formatter = pkgs.nixfmt-tree;
        };
    };
}
