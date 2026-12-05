# Notes for coding agents

Nix provides everything this project needs: toolchains, interpreters,
compilers, package managers, linters, formatters, language servers, scripts and
services all come from `flake.nix`. `flake.lock` and the language's lock file
pin them, so every machine gets the same environment.

## Rules

- Install nothing outside Nix: no `apt`, `brew`, `pip install`, `npm install -g`,
  `cargo install`, `go install`, `curl … | sh`, rustup, pyenv, nvm, asdf, mise or
  `nix profile install`, and no toolchain that a language tool downloads by
  itself. To add a tool, add it to the dev shell in `flake.nix`.
- Run commands in the dev shell: `nix develop -c <command>`, or inside
  `nix develop`. Where direnv is on (`.envrc`), a shell in this directory
  already has it.
- A project script (build steps, code generation, a release, a local service)
  is a Nix package, not a loose script that relies on what is on PATH: a
  `pkgs.writeShellApplication` with its tools in `runtimeInputs`, in `packages`
  (so `nix run .#<name>` runs it) and in the dev shell.
- What must pass is a check: tests, lints, type checks and formatting are
  derivations in `checks`, and `nix flake check` runs them all.
- `nix fmt` formats the project.
- Flakes only see files that git tracks. `git add` new files (`git add -N` is
  enough) before `nix build`, `nix develop` or `nix flake check`.
- Commit `flake.lock` and the language's lock file. `nix flake update` updates
  every input, `nix flake update <input>` one.
- Keep secrets out of Nix expressions: everything in the Nix store is readable
  by every user of the machine. Read secrets from the environment at run time.

## Pure where possible

Prefer pure constructs: packages and checks that Nix builds in its sandbox from
the locked inputs and lock files, so they give the same result everywhere.

You may choose an impure construct where it serves the work better, for
example a dev shell that lets the language's package manager fill a
project-local directory (`.venv`, `node_modules`), a build that needs
`--impure` to read the environment, or a tool that needs the network at run
time. Keep it inside Nix (in the dev shell or a `writeShellApplication`), keep
its state in a gitignored directory of the project, and say in a comment beside
it why it is impure.

## Decide; don't ask

Choose the tools, how Nix provides them, and whether a construct is pure or
impure yourself; don't ask the user about these. When the user names a tool,
use that tool, provided through Nix like everything else.

Where a tool comes from, first match wins:

1. nixpkgs (`nix search nixpkgs <name>`).
2. The tool's own flake, added as an input, with
   `inputs.nixpkgs.follows = "nixpkgs"` unless it must pin its own nixpkgs.
3. A derivation of your own in `nix/<name>.nix`, called with
   `pkgs.callPackage`: upstream's release binary with a pinned hash, or a build
   from source.

Libraries the code imports, and tools that must load the project's code (test
runners, type checkers), are dependencies in the language's manifest and lock
file, which Nix reads. Standalone tools come from nixpkgs.

## Platforms

The flake builds for x86_64-linux, aarch64-linux and aarch64-darwin. Guard
platform-specific code with `pkgs.stdenv.hostPlatform.isLinux` or `.isDarwin`.
`nix flake check --no-build --all-systems` checks that every platform
evaluates.

## This project

Started from the `uv` template of `github:nothumancode/nixos`: a Python
project managed by uv, on a CPython version that Nix provides, which Nix also
builds from `uv.lock` (uv2nix). Replace the placeholder name `example`
(`pyproject.toml`'s `name` and `[project.scripts]`, `src/example/`, the
import in `tests/`, the flake's `description`), then run `uv lock`. Keep this
section current: what the project is, and how to build, test and run it.

- Python: `.python-version` names the version, and uv reads the same file. Nix
  takes that CPython from nixpkgs-python: `3.14` is the newest 3.14 release,
  `3.14.2` that release. Keep `requires-python` in `pyproject.toml` in line
  with it. uv never downloads a Python here (`UV_PYTHON_DOWNLOADS=never`).
- Dependencies: `uv add <package>`, `uv add --dev <package>`,
  `uv remove <package>`. They change `pyproject.toml` and `uv.lock`; commit
  both. Never `pip install`.
- `nix develop` is pure: Nix builds its virtualenv from `uv.lock`, with every
  dependency group and the project installed editable. Run `python`, `pytest`
  and the project's scripts directly, not through `uv run`. After a dependency
  change, start the shell again; `nix develop -c` does that on every call, and
  direnv reloads by itself.
- `nix develop .#impure` lets uv manage `.venv` itself (`uv sync`, `uv run`):
  quicker for trying dependencies, and a way around a package that Nix can't
  build yet.
- `nix build` builds the application (`result/bin/example`), `nix run` runs
  it. `nix flake check` builds it and runs pytest, ruff and the formatting
  check. `nix fmt` runs ruff's formatter and nixfmt.
- A locked package that doesn't build is most often an sdist that needs its
  build system, or a wheel that needs a native library. Fix it in `overrides`
  in `flake.nix`, as https://pyproject-nix.github.io/uv2nix/overriding/ and
  https://pyproject-nix.github.io/pyproject.nix/builders/overriding.html
  describe.
