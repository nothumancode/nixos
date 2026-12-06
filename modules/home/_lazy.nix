# Lazy commands: a program that installs itself on first use rather than with
# the Home Manager profile. `lazy "mise"` is a small script, named like the
# program, that runs exactly the build pkgs.mise would have installed. Its
# first run fetches that build from the binary caches (or, if none has it,
# builds it from the same nixpkgs revision) and roots it against garbage
# collection in ~/.local/state/lazy/<program>; after that it starts straight
# away. An update replaces the root, so the old build can be collected.
#
# `lazy <package>` does the same for a package of this repo (pkgs/), which CI
# pushes to our cache as `package-<name>`, so the package must also be a flake
# package (perSystem.packages). Without a cached build, it is built from the
# derivation that evaluating the config left in the store, which only the
# machine that last rebuilt has.
#
# For big tools that not every machine or sandbox uses: the profile, and so the
# sandbox image, carries only the script. The command still needs Nix on PATH
# the first time. Only the program itself is installed lazily, not its shell
# completions or man pages.
#
# `LAZY_INSTALL_ONLY=1 <program>` installs it without running it: for a
# wrapper whose program starts this one under a deadline that a first download
# could miss (./agent-browser.nix).
#
# Plain Nix, not a module (the leading underscore):
#   lazy = import ./_lazy.nix { inherit pkgs; inherit (inputs) nixpkgs; };
{ pkgs, nixpkgs }:
attrOrPackage:
let
  inherit (pkgs) lib;
  fromNixpkgs = builtins.isString attrOrPackage;
  package = if fromNixpkgs then pkgs.${attrOrPackage} else attrOrPackage;
  name = package.meta.mainProgram or (lib.getName package);
  inherit (pkgs.stdenv.hostPlatform) system;
  # Without its string context, so the script names the build without
  # depending on it.
  out = builtins.unsafeDiscardStringContext (lib.getBin package).outPath;
  build =
    if fromNixpkgs then
      "github:NixOS/nixpkgs/${nixpkgs.rev}#legacyPackages.${system}.${attrOrPackage}"
    else
      "${builtins.unsafeDiscardStringContext package.drvPath}^${(lib.getBin package).outputName}";
in
pkgs.writeShellScriptBin name ''
  out=${out}
  root=''${XDG_STATE_HOME:-$HOME/.local/state}/lazy/${name}
  # Also when the build is already there but not rooted (another profile has
  # it, say), so garbage collection can't take it later.
  if [[ ! $root -ef $out ]]; then
    mkdir -p "''${root%/*}"
    [[ -e $out ]] || echo "${name}: installing on first use" >&2
    nix-store --realise "$out" --add-root "$root" >/dev/null ||
      nix build --out-link "$root" "${build}" ||
      exit
  fi
  [[ -z ''${LAZY_INSTALL_ONLY:-} ]] || exit 0
  exec "$out/bin/${name}" "$@"
''
