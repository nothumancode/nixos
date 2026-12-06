# The flake's systems: x86_64-linux (NixOS-WSL, other Linux, sandboxes) and
# aarch64-darwin (the Macs). flake-parts evaluates perSystem once for each, so
# per-system outputs (the formatter, packages) are written once. A machine of
# another system (e.g. aarch64-linux) needs its system added here.
{ inputs, ... }:
{
  # flake.modules.<class>.<name>: where every file puts its NixOS, nix-darwin
  # and Home Manager modules. They're also flake outputs (`modules`), so
  # another flake can import one, e.g. inputs.nixos.modules.homeManager.tmux.
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [
    "x86_64-linux"
    "aarch64-darwin"
  ];

  perSystem =
    { pkgs, system, ... }:
    {
      # The nixpkgs of perSystem and withSystem, used by the Home Manager
      # configurations and packages. NixOS hosts and Macs set nixpkgs.config
      # themselves (modules/nix.nix). Unfree: Claude Code.
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      # nixfmt over every .nix file git tracks. bun.nix is generated: bun2nix
      # rewrites it on every `bun install`, without the final newline nixfmt
      # adds.
      formatter = pkgs.nixfmt-tree.override {
        settings.global.excludes = [ "templates/bun/bun.nix" ];
      };
    };
}
