{
  description = "example: a Python project managed by uv";

  inputs = {
    # nixpkgs-unstable from the channel's tarball: updated once Hydra has built
    # it, served from the NixOS CDN, and fetched without GitHub's rate limits.
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    # perSystem below: the outputs written once for every system.
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    # Every CPython release, prebuilt in the nixpkgs-python.cachix.org binary
    # cache; .python-version picks one. Its builds are of the nixpkgs it pins,
    # so it doesn't follow ours. Without the cache Nix compiles CPython, which
    # takes minutes. Machines with github:nothumancode/nixos trust the cache
    # already; elsewhere, add it to nix.conf:
    #   extra-substituters = https://nixpkgs-python.cachix.org
    #   extra-trusted-public-keys = nixpkgs-python.cachix.org-1:hxjI7pFxTyuTHn2NkvWCrAUcNZLNS3ZAvfYNuYifcEU=
    nixpkgs-python.url = "github:cachix/nixpkgs-python";

    # uv.lock read by Nix: each locked package becomes a derivation, built
    # from its wheel or sdist.
    pyproject-nix.url = "github:pyproject-nix/pyproject.nix";
    pyproject-nix.inputs.nixpkgs.follows = "nixpkgs";
    uv2nix.url = "github:pyproject-nix/uv2nix";
    uv2nix.inputs.pyproject-nix.follows = "pyproject-nix";
    uv2nix.inputs.nixpkgs.follows = "nixpkgs";
    # Build systems (setuptools, hatchling, uv_build, ...) for packages built
    # from source.
    pyproject-build-systems.url = "github:pyproject-nix/build-system-pkgs";
    pyproject-build-systems.inputs.pyproject-nix.follows = "pyproject-nix";
    pyproject-build-systems.inputs.uv2nix.follows = "uv2nix";
    pyproject-build-systems.inputs.nixpkgs.follows = "nixpkgs";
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
          pyproject = lib.importTOML ./pyproject.toml;
          # The project's name as uv.lock and the package set spell it
          # (normalized, PEP 503): "My_App" is my-app.
          name = inputs.pyproject-nix.lib.pypa.normalizePackageName pyproject.project.name;

          # Python, and everything loaded into it, comes from the nixpkgs that
          # nixpkgs-python pins: a library from a newer nixpkgs could need a
          # newer glibc than the interpreter has. Tools that only run beside
          # it (uv, ruff) come from ours.
          pythonPkgs = inputs.nixpkgs-python.inputs.nixpkgs.legacyPackages.${system};
          # uv reads the same file. "3.14" is the newest 3.14 release, "3.14.2"
          # that release.
          python = inputs.nixpkgs-python.packages.${system}.${lib.trim (builtins.readFile ./.python-version)};

          workspace = inputs.uv2nix.lib.workspace.loadWorkspace { workspaceRoot = ./.; };

          # Fixes for locked packages that don't build as they are (AGENTS.md).
          overrides = final: prev: { };

          pythonSet =
            (pythonPkgs.callPackage inputs.pyproject-nix.build.packages { inherit python; }).overrideScope
              (
                lib.composeManyExtensions [
                  inputs.pyproject-build-systems.overlays.wheel
                  (workspace.mkPyprojectOverlay { sourcePreference = "wheel"; })
                  overrides
                ]
              );

          # Nix provides Python; uv never downloads one.
          uvEnv = {
            UV_PYTHON = python.interpreter;
            UV_PYTHON_DOWNLOADS = "never";
          };
        in
        {
          # The application alone: the project's scripts, without the
          # virtualenv's own python and activation scripts.
          packages.default = (pythonPkgs.callPackages inputs.pyproject-nix.build.util { }).mkApplication {
            venv = pythonSet.mkVirtualEnv "${name}-env" workspace.deps.default;
            package = pythonSet.${name};
          };

          checks = {
            package = config.packages.default;

            # The tests against the installed package, with every dependency
            # group.
            pytest =
              pythonPkgs.runCommand "${name}-pytest"
                {
                  nativeBuildInputs = [ (pythonSet.mkVirtualEnv "${name}-test-env" workspace.deps.all) ];
                }
                ''
                  cp -r --no-preserve=mode ${inputs.self} project
                  cd project
                  pytest -p no:cacheprovider
                  touch $out
                '';

            ruff = pkgs.runCommandLocal "${name}-ruff" { nativeBuildInputs = [ pkgs.ruff ]; } ''
              ruff check --no-cache ${inputs.self}
              touch $out
            '';

            formatting = config.formatter.check inputs.self;
          };

          # Pure: Nix builds the virtualenv from uv.lock, with every dependency
          # group and the project installed editable from $REPO_ROOT, so
          # changes to src/ apply without a rebuild.
          devShells.default =
            let
              editableSet = pythonSet.overrideScope (
                workspace.mkEditablePyprojectOverlay { root = "$REPO_ROOT"; }
              );
            in
            pkgs.mkShell {
              packages = [
                (editableSet.mkVirtualEnv "${name}-dev-env" workspace.deps.all)
                pkgs.uv
                pkgs.ruff
              ];
              # uv edits pyproject.toml and uv.lock; Nix installs.
              env = uvEnv // {
                UV_NO_SYNC = "1";
              };
              shellHook = ''
                unset PYTHONPATH
                export REPO_ROOT=$(git rev-parse --show-toplevel)
              '';
            };

          # Impure, chosen on purpose: uv installs into .venv itself (uv sync,
          # uv run), for trying dependencies quickly or using one Nix can't
          # build yet. Prebuilt wheels find the C++ runtime and zlib through
          # LD_LIBRARY_PATH, from the interpreter's nixpkgs.
          devShells.impure = pkgs.mkShell {
            packages = [
              python
              pkgs.uv
              pkgs.ruff
            ];
            env =
              uvEnv
              // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
                LD_LIBRARY_PATH = lib.makeLibraryPath [
                  pythonPkgs.stdenv.cc.cc.lib
                  pythonPkgs.zlib
                ];
              };
            shellHook = ''
              unset PYTHONPATH
            '';
          };

          # `nix fmt` formats Python (ruff) and Nix.
          formatter = pkgs.nixfmt-tree.override {
            runtimeInputs = [ pkgs.ruff ];
            settings.formatter.ruff-format = {
              command = "ruff";
              options = [ "format" ];
              includes = [ "*.py" ];
            };
          };
        };
    };
}
