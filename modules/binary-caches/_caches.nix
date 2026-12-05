# Binary caches every machine pulls from besides cache.nixos.org, as
# URL = public key. This file is the only list. It's plain Nix rather than a
# module (hence the "_"), so CI and the machine-setup skill's doctor read it
# with `nix eval -f` before anything is built; ./default.nix applies it.
{
  # Prebuilt Claude Code and pi (the llm-agents input).
  "https://cache.numtide.com" = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";

  # Every CPython release, prebuilt: projects from the uv template
  # (templates/uv) take their Python from github:cachix/nixpkgs-python, and
  # without this cache Nix compiles it.
  "https://nixpkgs-python.cachix.org" =
    "nixpkgs-python.cachix.org-1:hxjI7pFxTyuTHn2NkvWCrAUcNZLNS3ZAvfYNuYifcEU=";

  # Ours: everything `cache-push` uploads from these machines
  # (modules/home/cachix.nix).
  "https://nixos-rodat.cachix.org" =
    "nixos-rodat.cachix.org-1:qiiirTlQhDDm3H23LJbBtH12UTGMG1S31N7Xt91sfuU=";
}
