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

    # agents
    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs";
    agent-skills.url = "github:nothumancode/agents";
    agent-skills.flake = false;

    # cns (modules/home/cns.nix). It pins its own nixpkgs on purpose (its Bun
    # packaging depends on it), so it doesn't follow ours.
    capnshell.url = "github:thehumanworks/capnshell";

    # wit (modules/home/wit.nix).
    wit.url = "github:thehumanworks/wit";
    wit.inputs.nixpkgs.follows = "nixpkgs";

    # The flake's own structure (below).
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    import-tree.url = "github:denful/import-tree";
  };

  # The dendritic pattern: every .nix file under hosts/ and modules/ is a
  # flake-parts module, imported by import-tree, except paths with a part that
  # starts with "_" (plain Nix, such as data). Each file is one feature and
  # configures it for every kind of machine it applies to, as
  # flake.modules.<class>.<name> (classes nixos, darwin and homeManager); hosts
  # pick modules from there by name. README.md, Layout, has the map.
  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      inputs.import-tree [
        ./hosts
        ./modules
      ]
    );
}
