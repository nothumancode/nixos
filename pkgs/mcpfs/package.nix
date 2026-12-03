# mcpfs (https://github.com/openai/mcpfs): MCP servers as a read-only
# filesystem. Resources and skills become files, tools become executable
# scripts. Three binaries: mcpfs-fusefs mounts locally with Linux FUSE (the
# main program, `mcpfs-fusefs mount URI DIR`), mcpfs-virtiofs serves a Linux
# guest over vhost-user virtio-fs, and mcpfs is the helper the guest's tool
# scripts call. Linux only. Used by modules/home/mcpfs.nix.
#
# Built from source: upstream publishes no releases or tags, so this follows a
# commit on main (sources.json), versioned as nixpkgs does
# (0-unstable-<commit date>). CI builds and caches it, so machines download it.
#
# To update: pkgs/mcpfs/update.sh [rev], which points sources.json at main's
# latest commit (or the one given), then rebuild.
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  python3,
  runtimeShell,
}:
let
  sources = lib.importJSON ./sources.json;
in
rustPlatform.buildRustPackage {
  pname = "mcpfs";
  inherit (sources) version cargoHash;

  src = fetchFromGitHub {
    owner = "openai";
    repo = "mcpfs";
    inherit (sources) rev hash;
  };

  # The root crate is also the workspace: without --workspace, cargo builds
  # and tests only it (the guest helper), not the FUSE and virtio-fs daemons.
  cargoBuildFlags = [ "--workspace" ];
  cargoTestFlags = [ "--workspace" ];

  # HTTP servers go through reqwest's native-tls, i.e. OpenSSL, which trusts
  # /etc/ssl/certs (Zscaler's CA included where modules/zscaler adds it).
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ openssl ];

  # The tool and search scripts a mount generates start `#!/bin/bash`, which
  # NixOS doesn't have; `/usr/bin/env bash` works there, on other Linux and in
  # virtio-fs guests (which need Bash anyway). The tests that check the header
  # follow, and the ones that source a script with /bin/bash (and a PATH of
  # nothing) get the build's Bash.
  postPatch = ''
    substituteInPlace vfs/src/tool.rs vfs/src/search.rs vfs/src/tool/tests.rs \
      virtiofs/tests/vhost_user.rs fusefs/tests/mounted.py \
      --replace-fail '#!/bin/bash' '#!/usr/bin/env bash'
    substituteInPlace vfs/src/tool/tests.rs \
      --replace-fail 'Command::new("/bin/bash")' 'Command::new("${runtimeShell}")'
  '';

  # The tests start upstream's MCP server fixture (tests/mcp_server.py). The
  # live FUSE test is #[ignore]d upstream: it needs /dev/fuse.
  nativeCheckInputs = [ python3 ];

  meta = {
    description = "MCP servers as a read-only filesystem, over Linux FUSE or virtio-fs";
    homepage = "https://github.com/openai/mcpfs";
    # No releases: the commits up to this one.
    changelog = "https://github.com/openai/mcpfs/commits/${sources.rev}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "mcpfs-fusefs";
  };
}
