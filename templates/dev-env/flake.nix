{
  description = "example: development environment";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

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
          packages.hello = pkgs.writeShellApplication {
            name = "hello";
            runtimeInputs = [ pkgs.coreutils ];
            text = ''
              echo "Hello from $(basename "$PWD")"
            '';
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = [
            ]
            ++ builtins.attrValues config.packages;

            env = { };

            shellHook = "";
          };

          checks = config.packages // {
            devShell = config.devShells.default;
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
