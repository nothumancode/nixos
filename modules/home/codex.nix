# Codex with the same settings in Home Manager and `nix run .#codex`.
{ config, inputs, ... }:
{
  flake.modules.homeManager.codex =
    { pkgs, ... }:
    {
      programs.codex = {
        enable = true;
        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex;
        settings = {
          model = "gpt.6-2-astra";
          model_reasoning_effort = "xhigh";
        };
      };
    };

  perSystem =
    { homeConfig, pkgs, ... }:
    let
      hm = homeConfig [ config.flake.modules.homeManager.codex ];
    in
    {
      packages.codex = pkgs.writeShellApplication {
        name = "codex";
        runtimeInputs = [ pkgs.coreutils ];
        text = ''
          export CODEX_HOME="''${XDG_STATE_HOME:-$HOME/.local/state}/nix-run/codex"
          install -d -m 700 "$CODEX_HOME"
          ln -sfn ${hm.home.file.".codex/config.toml".source} "$CODEX_HOME/config.toml"
          exec ${hm.programs.codex.package}/bin/codex "$@"
        '';
      };
    };
}
