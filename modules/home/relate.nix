# RelateDB (https://relatedb.ai): an embedded property-graph database queried in
# Cypher. A graph is a directory, a single .rl file or memory; `relate` queries
# it, and `relate serve` hosts it over Bolt, HTTP or MCP. The CLI is upstream's
# release binary (pkgs/relate). Also a package, `nix run .#relate`, below.
#
# On its own for now, at the user's request (2026-12-03): homeManager.relate is
# defined, but no profile (core, machine) lists it, so no configuration
# installs it.
let
  relate = pkgs: pkgs.callPackage ../../pkgs/relate/package.nix { };
in
{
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
      # CI builds the skill too, so an update that breaks it fails there.
      checks.relate-skill = (relate pkgs).skill;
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
    in
    {
      home.packages = [ package ];

      # relate's agent skill, taken from the same binary so it always matches
      # it, for each agent Home Manager configures: each takes it only while
      # its programs.<agent>.enable is on, in that agent's own skills directory.
      # An agent installed some other way doesn't get it (`relate skill
      # install --agent <name>` there). pi's module has no skills option; pi
      # follows a linked skill directory.
      programs.claude-code.skills.relate = package.skill;
      programs.codex.skills.relate = package.skill;
      home.file."${pi.configDir}/skills/relate" = lib.mkIf pi.enable { source = package.skill; };
    };
}
