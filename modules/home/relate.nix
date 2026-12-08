{
  config,
  lib,
  pkgs,
  ...
}:
let
  package = pkgs.callPackage ../../pkgs/relate/package.nix { };
  pi = config.programs.pi-coding-agent;

  pinnedGuideFiles = builtins.fromJSON (builtins.readFile ../../pkgs/relate/skills.json);
  fetchGuide =
    name:
    pkgs.linkFarm name (
      lib.mapAttrs (
        path: hash:
        pkgs.fetchurl {
          url = "https://relatedb.ai/skills/${name}/${path}";
          inherit hash;
        }
      ) pinnedGuideFiles.${name}
    );
  skills = {
    relate = package.skill;
  }
  // lib.genAttrs [
    "relate-agent-memory"
    "relate-graphrag"
    "relate-schema-design"
    "relate-query-tuning"
  ] fetchGuide;
in
{
  imports = [
    ./claude.nix
    ./codex.nix
    ./pi.nix
  ];

  home.packages = [ package ];
  programs.claude-code.skills = skills;
  programs.codex.skills = skills;

  home.file = lib.mkIf pi.enable (
    lib.mapAttrs' (
      name: source: lib.nameValuePair "${pi.configDir}/skills/${name}" { inherit source; }
    ) skills
  );
}
