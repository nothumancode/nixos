# Flake templates (templates/): starting points for new projects, and for new
# features of this flake. `nix flake init -t github:nothumancode/nixos#<name>`
# copies one into the current directory, `nix flake new <dir> -t ...` into a
# new one, and `nix flake show github:nothumancode/nixos` lists them.
#
# Every template but `module` has an AGENTS.md (CLAUDE.md links to it) telling
# coding agents to get every tool, script and toolchain through Nix. The part
# before "## This project" is the same in each, and checks.templates-agents-md
# fails when they drift apart. CI builds every template from scratch
# (.github/workflows/templates.yml).
{ lib, ... }:
let
  templates = {
    generic = {
      description = "A flake with nothing in it yet: empty packages and checks, a bare dev shell, nixfmt";
      next = "Add what the project needs to `flake.nix`.";
    };
    dev-env = {
      description = "A dev shell for a project whose own tools build it, with its commands as Nix packages";
      next = "Add the tools to `devShells.default` and the project's commands to `packages`.";
    };
    module = {
      description = "A feature for a dendritic flake like this one: NixOS, nix-darwin and optional Home Manager parts in one file";
      next = "Rename `example.nix` and every `example` in it to the feature's name, then keep the parts it needs.";
    };
    uv = {
      description = "A Python project managed by uv, on a CPython version of your choice (nixpkgs-python), built by uv2nix";
      next = "`.python-version` picks the Python version; `uv add` adds dependencies.";
    };
    bun = {
      description = "A TypeScript project on Bun, built by bun2nix";
      next = "`bun add` adds dependencies and updates `bun.nix` for Nix.";
    };
    rust = {
      description = "A Rust project: toolchain from rust-toolchain.toml (rust-overlay), built by crane";
      next = "`rust-toolchain.toml` picks the toolchain; `cargo add` adds dependencies.";
    };
  };

  # The shared part of a template's AGENTS.md.
  shared =
    name:
    lib.head (lib.splitString "\n## This project\n" (lib.readFile ./../../templates/${name}/AGENTS.md));
  withAgents = lib.filter (name: lib.pathExists ./../../templates/${name}/AGENTS.md) (
    lib.attrNames templates
  );
in
{
  flake.templates =
    let
      all = lib.mapAttrs (name: t: {
        inherit (t) description;
        path = ./../../templates/${name};
        welcomeText = ''
          # ${name}

          ${t.description}.

          ${t.next} ${
            if lib.elem name withAgents then
              "Then `git add -A` (flakes only see files git tracks) and `nix develop`. AGENTS.md has the rest, for people and agents."
            else
              "Then `git add -N` it, so the flake sees it."
          }
        '';
      }) templates;
    in
    all // { default = all.generic; };

  perSystem =
    { pkgs, ... }:
    {
      checks.templates-agents-md =
        let
          reference = lib.head withAgents;
          drifted = lib.filter (name: shared name != shared reference) withAgents;
        in
        pkgs.runCommandLocal "templates-agents-md" { } (
          if drifted == [ ] then
            "touch $out"
          else
            ''
              echo "templates/{${lib.concatStringsSep "," drifted}}/AGENTS.md: the part before '## This project' differs from templates/${reference}/AGENTS.md. Keep it the same in every template." >&2
              exit 1
            ''
        );
    };
}
