# RelateDB (https://relatedb.ai): an embedded property-graph database queried in
# Cypher. A graph is a directory, a single .rl file or memory; `relate` queries
# it, and `relate serve` hosts it over Bolt, HTTP or MCP. The CLI is upstream's
# release binary (pkgs/relate). Also a package, `nix run .#relate`, below.
#
# In homeManager.core, so every machine and sandbox has it: agents keep this
# repo's knowledge graph in .brain with it (.agents/skills/knowledge).
let
  relate = pkgs: pkgs.callPackage ../../pkgs/relate/package.nix { };

  # The website guides are separate from the binary's built-in skill. Keep
  # their relative reference paths intact so agents can read them offline.
  skillFiles = builtins.fromJSON (builtins.readFile ../../pkgs/relate/skills.json);
  relateSkill =
    pkgs: name:
    if name == "relate" then
      (relate pkgs).skill
    else
      pkgs.linkFarm name (
        builtins.mapAttrs (
          path: hash:
          pkgs.fetchurl {
            url = "https://relatedb.ai/skills/${name}/${path}";
            inherit hash;
          }
        ) skillFiles.${name}
      );
in
{
  flake.lib.relateSkill = relateSkill;

  # The CLI without Home Manager or an install: `nix run .#relate -- <args>`
  # here, `nix run github:nothumancode/nixos#relate` anywhere. It has no
  # config of ours to keep apart: its own state (install id, preferences) is in
  # ~/.config/relate, and graphs are wherever -d points. It installs no agent
  # skill; without Home Manager, `relate skill install` does that, and must be
  # run again after each update (`relate skill check` tells).
  perSystem =
    { pkgs, ... }:
    {
      packages.relate = relate pkgs;
      # Build every guide, even ones no harness currently selects.
      checks = builtins.mapAttrs (name: _: relateSkill pkgs name) skillFiles // {
        relate-skill = (relate pkgs).skill;
      };
    };

  flake.modules.homeManager.relate =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      package = relate pkgs;
      pi = config.programs.pi-coding-agent;
      # The bundled skill and four separate task guides travel with the CLI.
      skills = lib.genAttrs [
        "relate"
        "relate-agent-memory"
        "relate-graphrag"
        "relate-schema-design"
        "relate-query-tuning"
      ] (relateSkill pkgs);
    in
    {
      home.packages = [ package ];
      programs.claude-code.skills = skills;
      programs.codex.skills = skills;

      # pi follows linked skill directories; its module has no skills option.
      home.file = lib.mkIf pi.enable (
        lib.mapAttrs' (
          name: source: lib.nameValuePair "${pi.configDir}/skills/${name}" { inherit source; }
        ) skills
      );
    };
}
