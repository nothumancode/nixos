{
  description = "rodat's NixOS, nix-darwin and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    rex.url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";
    agent-skills.url = "github:nothumancode/agents";
    agent-skills.flake = false;

    capnshell.url = "github:thehumanworks/capnshell";

    wit.url = "github:thehumanworks/wit";
    wit.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      nixosHost =
        configName: hostModule:
        lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./modules/nixos.nix
            hostModule
            { host.configName = configName; }
          ];
        };

      darwinHost =
        configName:
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./modules/darwin.nix
            { host.configName = configName; }
          ];
        };

      pkgsBySystem = lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        }
      );
      perSystem = f: lib.mapAttrs (_: f) pkgsBySystem;
      systemOf = pkgs: pkgs.stdenv.hostPlatform.system;

      templates = import ./templates { inherit lib; };
    in
    {
      nixosConfigurations = lib.mapAttrs nixosHost {
        rodat = ./hosts/wsl.nix;
        beelink = ./hosts/beelink;
      };

      darwinConfigurations = lib.genAttrs [ "studio" "mini" ] darwinHost;

      homeConfigurations.sandbox = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsBySystem.x86_64-linux;
        extraSpecialArgs = { inherit inputs; };
        modules = [ ./hosts/sandbox/home.nix ];
      };

      packages = perSystem (
        pkgs:
        import ./packages.nix { inherit inputs pkgs; }
        // lib.optionalAttrs (systemOf pkgs == "x86_64-linux") {
          sandbox-image = import ./hosts/sandbox/image.nix {
            inherit inputs pkgs;
            home = self.homeConfigurations.sandbox;
          };
        }
      );

      checks =
        let
          packageChecks = perSystem (
            pkgs:
            lib.mapAttrs' (name: lib.nameValuePair "package-${name}") (
              removeAttrs self.packages.${systemOf pkgs} [ "sandbox-image" ]
            )
            // {
              templates-agents-md = templates.agentsCheck pkgs;
            }
          );

          configurationChecks =
            prefix: build: configurations:
            lib.mapAttrsToList (name: configuration: {
              ${systemOf configuration.pkgs}."${prefix}-${name}" = build configuration;
            }) configurations;

          systemClosure = configuration: configuration.config.system.build.toplevel;
          homeGeneration = configuration: configuration.activationPackage;
        in
        lib.foldl' lib.recursiveUpdate packageChecks (
          configurationChecks "nixos" systemClosure self.nixosConfigurations
          ++ configurationChecks "darwin" systemClosure self.darwinConfigurations
          ++ configurationChecks "home" homeGeneration self.homeConfigurations
        );

      formatter = perSystem (
        pkgs:
        pkgs.nixfmt-tree.override {
          settings.global.excludes = [ "templates/bun/bun.nix" ];
        }
      );

      inherit (templates) templates;

      homeManagerModules.mise = ./modules/home/mise.nix;
    };
}
