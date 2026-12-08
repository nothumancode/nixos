# Notes for coding agents

Nix provides everything this project needs: toolchains, interpreters,
compilers, package managers, linters, formatters, language servers, scripts and
services all come from `flake.nix`. `flake.lock` and the language's lock file
pin them, so every machine gets the same environment.

## Rules

- Install nothing outside Nix: no `apt`, `brew`, `pip install`, `npm install -g`,
  `cargo install`, `go install`, `curl … | sh`, rustup, pyenv, nvm, asdf, mise,
  `nix profile install` or `nix-env -i`, and no toolchain that a language tool
  downloads by itself. A tool the project needs goes in the dev shell in
  `flake.nix`.
- A tool that you need once and the project doesn't (to inspect a file, to
  convert data) runs from the locked nixpkgs without being added:
  `nix shell --inputs-from . nixpkgs#<package> -c <command>`. Not `npx`,
  `bunx`, `uvx` or `pipx`: they download versions that no lock file pins.
- Run the project's commands in its dev shell: `nix develop -c <command>`. A
  shell that an agent's tool starts is usually not in it: direnv's hook
  doesn't run there, and `nix develop` without `-c` waits for input. Leave out
  the prefix only where `$IN_NIX_SHELL` is set, and not after a change to
  `flake.nix` or a lock file: an environment that started before the change
  doesn't have it.
- A project script (build steps, code generation, a release, a local service)
  is a Nix package, not a loose script that relies on what is on PATH: a
  `pkgs.writeShellApplication` with its tools in `runtimeInputs`, in `packages`
  (so `nix run .#<name>` runs it) and in the dev shell.
- What must pass is a check: tests, lints, type checks and formatting are
  derivations in `checks`, and `nix flake check` runs them all.
- `nix fmt` formats the project. Before you call a change done, run `nix fmt`,
  then `nix flake check`, and fix what fails.
- Flakes only see files that git tracks. `git add` new files (`git add -N` is
  enough) before `nix build`, `nix develop` or `nix flake check`.
- Commit `flake.lock` and the language's lock file. `nix flake update` updates
  every input, `nix flake update <input>` one.
- Keep secrets out of Nix expressions and out of git: everything in the Nix
  store is readable by every user of the machine, and a flake copies every file
  that git tracks into the store. Read secrets from the environment at run
  time, for example from a `.env` file, which `.gitignore` keeps out of git.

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

1. nixpkgs. `nix search --inputs-from . nixpkgs <name>` searches the nixpkgs
   that `flake.lock` pins (about a minute the first time);
   `nix eval --inputs-from . --raw nixpkgs#<attribute>.version` checks one
   attribute.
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

Started from the `rust` template of `github:nothumancode/nixos`: a Rust
project whose toolchain and builds come from Nix. Replace the placeholder name
`example` (`Cargo.toml`'s `name` and the flake's `description`), then
`nix develop -c cargo update --workspace`. Keep this section current: what the
project is, and how to build, test and run it.

- Toolchain: `rust-toolchain.toml` names the channel or version and its
  components; Nix provides exactly that toolchain (rust-overlay), and cargo and
  editors read the same file. Never use rustup. A target for cross-compiling
  goes in its `targets` list.
- Dependencies: `cargo add <crate>`, `cargo remove <crate>`; commit
  `Cargo.lock`. A crate that links a native library needs it in `commonArgs` in
  `flake.nix`: the library in `buildInputs`, `pkgs.pkg-config` in
  `nativeBuildInputs`. The dev shell takes them from there too.
- In the dev shell, `cargo build`, `cargo test`, `cargo clippy` and
  `cargo run` work as usual, with `target/` as cargo's cache.
- `nix build` builds the package (crane, offline, from `Cargo.lock`);
  `nix run` runs it. `nix flake check` builds it, runs the tests and
  clippy with warnings as errors, and checks formatting. `nix fmt` runs
  rustfmt with `Cargo.toml`'s edition, and nixfmt.
- Each check is a crane derivation in `flake.nix` that reuses the built
  dependencies (`cargoArtifacts`). crane has more, such as `cargoNextest`,
  `cargoDoc`, `cargoAudit` and `cargoDeny`.
- `flake.nix` has no comments; this section explains it. Its nixpkgs is
  nixpkgs-unstable from the channel's tarball: updated once Hydra has built
  it, served from the NixOS CDN, and fetched without GitHub's rate limits.
- `commonArgs` is what every cargo derivation shares. Its source holds only
  Cargo files and Rust sources, so other changes rebuild nothing.
  `cargoArtifacts` is the dependencies alone, built once.
- The package doesn't run tests (`doCheck = false`); `checks.test` does.
