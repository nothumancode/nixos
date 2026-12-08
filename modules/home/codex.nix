{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  modelDefaults = {
    model = "gpt-6.2-astra";
    model_reasoning_effort = "xhigh";
  };
in
{
  programs.codex = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex;
    settings = lib.mkMerge [
      modelDefaults
    ];
  };
}
