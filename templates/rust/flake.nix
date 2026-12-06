{
  description = "example: a Rust project";

  inputs = {
    # nixpkgs-unstable from the channel's tarball: updated once Hydra has built
    # it, served from the NixOS CDN, and fetched without GitHub's rate limits.
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    # perSystem below: the outputs written once for every system.
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    # The toolchain that rust-toolchain.toml names, from the Rust project's
    # own release builds.
    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";

    # Cargo builds as derivations, with the dependencies built once and
    # reused by the package and every check.
    crane.url = "github:ipetkov/crane";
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
          toolchain = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
          craneLib = (inputs.crane.mkLib pkgs).overrideToolchain (_: toolchain);

          # What every cargo derivation shares. Only Cargo files and Rust
          # sources go in, so other changes don't rebuild anything.
          commonArgs = {
            src = craneLib.cleanCargoSource ./.;
            strictDeps = true;

            # Native libraries the crates link against, e.g. pkgs.openssl,
            # with pkgs.pkg-config in nativeBuildInputs to find them.
            buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.libiconv ];
            nativeBuildInputs = [ ];
          };

          # The dependencies alone, built once for everything below.
          cargoArtifacts = craneLib.buildDepsOnly commonArgs;
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [ inputs.rust-overlay.overlays.default ];
          };

          packages.default = craneLib.buildPackage (
            commonArgs
            // {
              inherit cargoArtifacts;
              # The tests run in checks.test instead.
              doCheck = false;
            }
          );

          checks = {
            package = config.packages.default;
            test = craneLib.cargoTest (commonArgs // { inherit cargoArtifacts; });
            clippy = craneLib.cargoClippy (
              commonArgs
              // {
                inherit cargoArtifacts;
                cargoClippyExtraArgs = "--all-targets -- --deny warnings";
              }
            );
            formatting = config.formatter.check inputs.self;
          };

          # The toolchain, plus everything the checks build with.
          devShells.default = craneLib.devShell {
            inherit (config) checks;
            packages = [ ];
          };

          # `nix fmt` formats Rust (rustfmt, with Cargo.toml's edition) and Nix.
          formatter = pkgs.nixfmt-tree.override {
            runtimeInputs = [ toolchain ];
            settings.formatter.rustfmt = {
              command = "rustfmt";
              options = [
                "--edition"
                (lib.importTOML ./Cargo.toml).package.edition
              ];
              includes = [ "*.rs" ];
            };
          };
        };
    };
}
