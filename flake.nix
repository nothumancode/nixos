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
  };

  outputs =
    inputs@{ nixpkgs, home-manager, ... }:
    let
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
        spaces-nixos-01 = mkNixos ./hosts/spaces-nixos-01;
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
    };
}
