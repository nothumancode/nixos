{
  description = "example: a TypeScript project on Bun";

  inputs = {
    # nixpkgs-unstable from the channel's tarball: updated once Hydra has built
    # it, served from the NixOS CDN, and fetched without GitHub's rate limits.
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    # perSystem below: the outputs written once for every system.
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    # bun.lock read by Nix: its CLI writes bun.nix, every package with its
    # hash, and its builders install from that without network access.
    # Mic92's fork, which numtide's llm-agents also uses: nix-community's
    # 2.1.2 (its latest release) can't read the bun.lock of Bun 1.4 (version
    # 2). Go back to github:nix-community/bun2nix once a release can.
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

          # Every package in bun.lock, fetched by hash, as Bun's install cache.
          bunDeps = bun2nix.fetchBunDeps { bunNix = ./bun.nix; };

          # Runs one of package.json's scripts on the project, with
          # node_modules installed from bunDeps, as a check.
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
          # A single executable (`bun build --compile`) from package.json's
          # name, version and module.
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
              # package.json's postinstall runs it to keep bun.nix in step
              # with bun.lock.
              bun2nix
            ];
            # Impure, chosen on purpose: Bun installs node_modules from
            # bun.lock for editors and `bun run`; Nix builds use bun.nix
            # instead. Quick and quiet when nothing changed.
            shellHook = ''
              bun install --frozen-lockfile --silent
            '';
          };

          # `nix fmt` formats TypeScript, JavaScript and JSON (Biome, set up
          # in biome.json) and Nix.
          formatter = pkgs.nixfmt-tree.override {
            runtimeInputs = [ pkgs.biome ];
            # Written by bun2nix, not by hand.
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
