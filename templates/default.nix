{ lib }:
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

  names = lib.attrNames templates;

  shared = name: lib.head (lib.splitString "\n## This project\n" (lib.readFile ./${name}/AGENTS.md));

  all = lib.mapAttrs (name: t: {
    inherit (t) description;
    path = ./${name};
    welcomeText = ''
      # ${name}

      ${t.description}.

      ${t.next} Then `git add -A` (flakes only see files git tracks) and `nix develop`. AGENTS.md has the rest, for people and agents.
    '';
  }) templates;
in
{
  templates = all // {
    default = all.generic;
  };

  agentsCheck =
    pkgs:
    let
      reference = lib.head names;
      drifted = lib.filter (name: shared name != shared reference) names;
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
}
