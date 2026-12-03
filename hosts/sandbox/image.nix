# The sandbox image (packages.x86_64-linux.sandbox-image): an OCI image for
# Modal and Vercel sandboxes with homeConfigurations.sandbox already applied, so
# a sandbox starts with nothing to install, link or activate.
#
# What Home Manager's activation would do happens here, at build time: every
# file of the generation is linked into /root exactly as `home-manager switch`
# links it, and ~/.nix-profile points at the generation's packages. The rest
# of activation (systemd, onChange hooks) has nothing to do in a fresh
# container. Sandboxes aren't switched in place: a new image replaces them.
#
# Nix is included, single-user as root, with this repo's binary caches, so
# agents can use `nix develop` and `nix run` in projects. `nixpkgs` in flake
# references and NIX_PATH is the image's own nixpkgs, as on NixOS: pinned, and
# already in the image. There's no global flake registry, whose entries move:
# other flakes need full references (github:owner/repo). Builds are sandboxed (tested on Vercel); where the
# kernel can't, Nix falls back to unsandboxed builds (sandbox-fallback). If
# builds fail under Modal's gVisor, run with NIX_CONFIG='sandbox = false'.
#
#   nix build .#sandbox-image && ./result | docker load
#   docker run --rm -it sandbox:<tag>
{
  config,
  inputs,
  lib,
  ...
}:
let
  home = config.flake.homeConfigurations.sandbox;
  inherit (inputs) nixpkgs;
  caches = config.binaryCaches;
in
{
  perSystem =
    { pkgs, system, ... }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        sandbox-image =
          let
            hm = home.config;

            # `nixpkgs` resolves to the image's nixpkgs, as nixpkgs.flake does on NixOS.
            registry = pkgs.writeText "registry.json" (
              builtins.toJSON {
                version = 2;
                flakes = [
                  {
                    from = {
                      type = "indirect";
                      id = "nixpkgs";
                    };
                    to = {
                      type = "path";
                      path = nixpkgs.outPath;
                      inherit (nixpkgs) lastModified narHash rev;
                    };
                  }
                ];
              }
            );

            # The image's own /etc: root's home is /root (dockerTools.fakeNss uses
            # /var/empty), Nix's settings, and a reference to the generation so the
            # Nix database registers its whole closure (includeNixDB only registers
            # the closure of `contents`).
            etc = pkgs.runCommand "sandbox-etc" { } ''
              mkdir -p $out/etc/nix
              cat > $out/etc/passwd <<'EOF'
              root:x:0:0:root:/root:/bin/bash
              nobody:x:65534:65534:nobody:/var/empty:/bin/false
              EOF
              cat > $out/etc/group <<'EOF'
              root:x:0:
              nogroup:x:65534:
              EOF
              echo 'hosts: files dns' > $out/etc/nsswitch.conf
              cp ${registry} $out/etc/nix/registry.json
              cat > $out/etc/nix/nix.conf <<'EOF'
              experimental-features = nix-command flakes
              build-users-group =
              nix-path = nixpkgs=flake:nixpkgs
              flake-registry =
              extra-substituters = ${toString (lib.attrNames caches)}
              extra-trusted-public-keys = ${toString (lib.attrValues caches)}
              EOF
              echo ${home.activationPackage} > $out/etc/home-manager-generation
            '';

            # Variables Home Manager sets in login shells, for commands the platform
            # runs without one. They must be plain values: nothing expands them here.
            sessionVariables = lib.mapAttrsToList (name: value: "${name}=${toString value}") (
              hm.home.sessionVariables
            );
          in
          assert lib.all (v: !(lib.hasInfix "$" v)) sessionVariables;
          pkgs.dockerTools.streamLayeredImage {
            name = "sandbox";

            # A base userland for agents and scripts (Home Manager's packages assume the
            # OS provides these), then Nix and the image's /etc.
            contents = [
              pkgs.bashInteractive
              pkgs.coreutils
              pkgs.curl
              pkgs.diffutils
              pkgs.findutils
              pkgs.gawk
              pkgs.gnugrep
              pkgs.gnused
              pkgs.gnutar
              pkgs.gzip
              pkgs.less
              pkgs.procps
              pkgs.which
              pkgs.xz
              pkgs.nix
              pkgs.dockerTools.binSh
              pkgs.dockerTools.usrBinEnv
              pkgs.dockerTools.caCertificates
              etc
            ];
            includeNixDB = true;

            # As Home Manager's linkGeneration: each file or symlink in home-files gets
            # a symlink at the same path under $HOME, in real directories.
            extraCommands = ''
              mkdir -m 1777 tmp
              mkdir -m 0700 root
              files=${hm.home-files}
              (cd "$files" && find . \( -type f -o -type l \) -printf '%P\0') |
                while IFS= read -r -d "" rel; do
                  mkdir -p "root/$(dirname "$rel")"
                  ln -s "$files/$rel" "root/$rel"
                done
              ln -s ${hm.home.path} root/.nix-profile

              # The profile is also on the default PATH, for platforms that don't pass
              # on the image's environment. `bash -l -c` adds the session variables.
              mkdir -p usr/local
              ln -s /root/.nix-profile/bin usr/local/bin
            '';

            config = {
              Cmd = [
                "/bin/bash"
                "-l"
              ];
              WorkingDir = "/root";
              Env = [
                "HOME=/root"
                "USER=root"
                "SHELL=/bin/bash"
                "PATH=/root/.nix-profile/bin:/bin:/usr/bin"
                "LANG=C.UTF-8"
                "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt"
                "NIX_SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt"
              ]
              ++ sessionVariables;
            };
          };
      };
    };
}
