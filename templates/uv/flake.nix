{
  description = "example: a Python project managed by uv";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    nixpkgs-python.url = "github:cachix/nixpkgs-python";

    pyproject-nix.url = "github:pyproject-nix/pyproject.nix";
    pyproject-nix.inputs.nixpkgs.follows = "nixpkgs";
    uv2nix.url = "github:pyproject-nix/uv2nix";
    uv2nix.inputs.pyproject-nix.follows = "pyproject-nix";
    uv2nix.inputs.nixpkgs.follows = "nixpkgs";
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
          name = inputs.pyproject-nix.lib.pypa.normalizePackageName pyproject.project.name;

          pythonPkgs = inputs.nixpkgs-python.inputs.nixpkgs.legacyPackages.${system};
          python = inputs.nixpkgs-python.packages.${system}.${lib.trim (builtins.readFile ./.python-version)};

          workspace = inputs.uv2nix.lib.workspace.loadWorkspace { workspaceRoot = ./.; };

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

          uvEnv = {
            UV_PYTHON = python.interpreter;
            UV_PYTHON_DOWNLOADS = "never";
          };
        in
        {
          packages.default = (pythonPkgs.callPackages inputs.pyproject-nix.build.util { }).mkApplication {
            venv = pythonSet.mkVirtualEnv "${name}-env" workspace.deps.default;
            package = pythonSet.${name};
          };

          checks = {
            package = config.packages.default;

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
              env = uvEnv // {
                UV_NO_SYNC = "1";
              };
              shellHook = ''
                unset PYTHONPATH
                export REPO_ROOT=$(git rev-parse --show-toplevel)
              '';
            };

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
