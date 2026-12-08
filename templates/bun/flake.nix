{
  description = "example: a TypeScript project on Bun";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    bun2nix.url = "github:Mic92/bun2nix";
    bun2nix.inputs.nixpkgs.follows = "nixpkgs";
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
        {
          config,
          lib,
          pkgs,
          system,
          ...
        }:
        let
          inherit (lib.importJSON ./package.json) name;
          bun2nix = inputs.bun2nix.packages.${system}.default;

          bunDeps = bun2nix.fetchBunDeps { bunNix = ./bun.nix; };

          bunScript =
            script:
            pkgs.stdenv.mkDerivation {
              name = "${name}-${script}";
              src = inputs.self;
              nativeBuildInputs = [ bun2nix.hook ];
              inherit bunDeps;
              dontUseBunBuild = true;
              dontUseBunCheck = true;
              dontUseBunInstall = true;
              buildPhase = ''
                runHook preBuild
                bun run ${script}
                runHook postBuild
              '';
              installPhase = ''
                touch $out
              '';
            };
        in
        {
          packages.default = bun2nix.mkDerivation {
            packageJson = ./package.json;
            src = inputs.self;
            inherit bunDeps;
          };

          checks = {
            package = config.packages.default;
            test = bunScript "test";
            typecheck = bunScript "typecheck";
            lint = pkgs.runCommandLocal "${name}-lint" { nativeBuildInputs = [ pkgs.biome ]; } ''
              cd ${inputs.self}
              biome lint .
              touch $out
            '';
            formatting = config.formatter.check inputs.self;
          };

          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.bun
              pkgs.biome
              bun2nix
            ];
            shellHook = ''
              bun install --frozen-lockfile --silent
            '';
          };

          formatter = pkgs.nixfmt-tree.override {
            runtimeInputs = [ pkgs.biome ];
            settings.global.excludes = [ "bun.nix" ];
            settings.formatter.biome = {
              command = "biome";
              options = [
                "format"
                "--write"
              ];
              includes = [
                "*.ts"
                "*.tsx"
                "*.js"
                "*.jsx"
                "*.json"
              ];
            };
          };
        };
    };
}
