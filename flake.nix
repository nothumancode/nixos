{
  description = "rodat's NixOS and Home Manager configuration";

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
      nix-darwin,
      home-manager,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

      # A NixOS machine. The host directory imports modules/nixos, which brings
      # in the shared Home Manager config for rodat.
      mkNixos =
        hostModule:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ hostModule ];
        };

      # A Mac. The host directory imports modules/darwin, which brings in the
      # shared Home Manager config for rodat.
      mkDarwin =
        hostModule:
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit inputs; };
          modules = [ hostModule ];
        };

      # Home Manager on its own, for Linux machines that don't run NixOS.
      mkHome =
        {
          system,
          username ? "rodat",
          homeDirectory ? "/home/${username}",
          modules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsFor system;
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./modules/home
            ./modules/home/standalone.nix
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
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

      # Each host sets programs.nh.flake to its own name, so the Macs' hostnames
      # don't matter. First switch: see the machine-setup skill.
      darwinConfigurations = {
        studio = mkDarwin ./hosts/studio;
        mini = mkDarwin ./hosts/mini;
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

        # Modal and Vercel sandboxes: the portable core as root, without
        # secrets or services. Used through the sandbox image below.
        sandbox = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsFor "x86_64-linux";
          extraSpecialArgs = { inherit inputs; };
          modules = [ ./hosts/sandbox/home.nix ];
        };
      };

      # The sandbox image, with homeConfigurations.sandbox already applied
      # (hosts/sandbox/image.nix). CI publishes it on pushes to main.
      packages.x86_64-linux.sandbox-image = import ./hosts/sandbox/image.nix {
        inherit lib nixpkgs;
        pkgs = pkgsFor "x86_64-linux";
        home = self.homeConfigurations.sandbox;
      };

      # Every configuration above, by system: "nixos-<name>" is a NixOS
      # system, "darwin-<name>" a nix-darwin system and "home-<name>" a Home
      # Manager generation. CI builds each system's checks on a runner of that
      # system and pushes them to the binary cache (.github/workflows/build.yml),
      # so new entries are cached without touching CI. `nix flake check` builds
      # them too.
      checks =
        let
          byName =
            prefix: build: configs:
            lib.mapAttrsToList (name: config: {
              ${config.pkgs.stdenv.hostPlatform.system}."${prefix}-${name}" = build config;
            }) configs;
        in
        lib.foldl' lib.recursiveUpdate { } (
          byName "nixos" (config: config.config.system.build.toplevel) self.nixosConfigurations
          ++ byName "darwin" (config: config.config.system.build.toplevel) self.darwinConfigurations
          ++ byName "home" (config: config.activationPackage) self.homeConfigurations
        );

      formatter = lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ] (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
