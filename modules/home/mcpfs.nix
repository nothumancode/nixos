# mcpfs (https://github.com/openai/mcpfs): mounts MCP servers as a read-only
# filesystem, so agents and shells read resources and skills as files and run
# tools as commands. Built from source (pkgs/mcpfs; upstream has no releases).
# Linux only: it needs FUSE (or a VM for virtio-fs). Also a package,
# `nix run .#mcpfs`, below.
#
# On its own for now, at the user's request (2026-12-03): homeManager.mcpfs is
# defined, but no profile (core, machine) lists it, so no configuration
# installs it.
let
  mcpfs = pkgs: pkgs.callPackage ../../pkgs/mcpfs/package.nix { };
in
{
  # Without Home Manager or an install: `nix run .#mcpfs -- mount URI DIR`
  # here (mcpfs-fusefs), `nix run github:nothumancode/nixos#mcpfs` anywhere;
  # `nix shell .#mcpfs` for mcpfs-virtiofs and the guest helper too. It has
  # no config or state of its own. Tool scripts call the binary by its store
  # path, so keep it in the store (don't garbage-collect) while mounted.
  perSystem =
    { lib, pkgs, ... }:
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux { mcpfs = mcpfs pkgs; };
    };

  # Mounting as a user (not root) needs the setuid fusermount3, which NixOS
  # installs only with programs.fuse; the user approved it on every NixOS host
  # (2026-12-03), so `nix run .#mcpfs` mounts there without sudo. Root, as in
  # the sandboxes, mounts without it. Other Linux takes fusermount3 from the
  # distribution (e.g. Debian's fuse3 package).
  flake.modules.nixos.base.programs.fuse.enable = true;

  flake.modules.homeManager.mcpfs =
    { lib, pkgs, ... }:
    {
      home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux (mcpfs pkgs);
    };
}
