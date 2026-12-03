# pi, configured from ./config.nix, which ./package.nix also uses for
# `nix run github:nothumancode/nixos#pi`. Change the configuration there.
{ inputs, pkgs, ... }:
let
  piConfig = import ./config.nix;
in
{
  programs.pi-coding-agent = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi;
    inherit (piConfig) settings models;
  };

  home.file.".pi/agent/mcp.json".text = builtins.toJSON piConfig.mcp;
}
