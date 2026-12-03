{
  description = "rodat's NixOS and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    rex.url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    # cns (modules/home/cns.nix). It pins its own nixpkgs on purpose (its Bun
    # packaging depends on it), so it doesn't follow ours.
    capnshell.url = "github:thehumanworks/capnshell";

    # wit (modules/home/wit.nix).
    wit.url = "github:thehumanworks/wit";
    wit.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      # A NixOS machine. The host directory imports modules/nixos, which brings
      # in the shared Home Manager config for rodat.
      mkNixos =
        hostModule:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ hostModule ];
        };

      # Home Manager on its own, for Linux machines that don't run NixOS.
      mkHome =
        {
          system,
          username ? "rodat",
          modules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./modules/home
            ./modules/home/standalone.nix
            {
              home.username = username;
              home.homeDirectory = "/home/${username}";
            }
          ]
          ++ modules;
        };
    in
    {
      nixosConfigurations = {
        # NixOS-WSL. Named "rodat" rather than after its hostname ("nixos"), so
        # nh is pointed at "#rodat" in hosts/wsl.
        rodat = mkNixos ./hosts/wsl;
      };

      # `nh home switch` and `home-manager switch --flake ~/nixos` pick
      # "<user>@<hostname>" if it exists and fall back to "<user>". Add a
      # per-machine entry for a different architecture or username, or for
      # machine-specific settings, e.g.
      #   "rodat@pi" = mkHome { system = "aarch64-linux"; };
      #   "rodat@work" = mkHome {
      #     system = "x86_64-linux";
      #     modules = [ { zscaler.enable = true; } ];
      #   };
      homeConfigurations = {
        # Any other x86_64 Linux machine where the user is rodat.
        rodat = mkHome { system = "x86_64-linux"; };
      };

      # Parts of the config that work without it, on every system llm-agents
      # builds pi for.
      packages = lib.mapAttrs (system: agents: {
        # pi configured as in Home Manager (modules/home/pi), with its own
        # agent directory: `nix run github:nothumancode/nixos#pi`.
        pi = nixpkgs.legacyPackages.${system}.callPackage ./modules/home/pi/package.nix {
          inherit (agents) pi;
        };
      }) (lib.filterAttrs (_: agents: agents ? pi) inputs.llm-agents.packages);

      # Every configuration and package above, by system: "nixos-<name>" is a
      # NixOS system, "home-<name>" a Home Manager generation and
      # "package-<name>" a package. CI builds the x86_64-linux ones and pushes
      # them to the binary cache (.github/workflows/build.yml), so new entries
      # are cached without touching CI. `nix flake check` builds them too.
      checks =
        let
          byName =
            prefix: build: configs:
            lib.mapAttrsToList (name: config: {
              ${config.pkgs.stdenv.hostPlatform.system}."${prefix}-${name}" = build config;
            }) configs;
          packages = lib.mapAttrsToList (system: packages: {
            ${system} = lib.mapAttrs' (name: lib.nameValuePair "package-${name}") packages;
          }) self.packages;
        in
        lib.foldl' lib.recursiveUpdate { } (
          byName "nixos" (config: config.config.system.build.toplevel) self.nixosConfigurations
          ++ byName "home" (config: config.activationPackage) self.homeConfigurations
          ++ packages
        );
    };
}
