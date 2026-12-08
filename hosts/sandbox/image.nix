{
  inputs,
  pkgs,
  home,
}:
let
  inherit (pkgs) lib;
  inherit (inputs) nixpkgs;
  binaryCaches = import ../../modules/caches.nix;
  homeConfig = home.config;

  nixpkgsOnlyRegistry = pkgs.writeText "registry.json" (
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

  etcFiles = pkgs.runCommand "sandbox-etc" { } ''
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
    cp ${nixpkgsOnlyRegistry} $out/etc/nix/registry.json
    cat > $out/etc/nix/nix.conf <<'EOF'
    experimental-features = nix-command flakes
    build-users-group =
    nix-path = nixpkgs=flake:nixpkgs
    flake-registry =
    extra-substituters = ${toString (lib.attrNames binaryCaches)}
    extra-trusted-public-keys = ${toString (lib.attrValues binaryCaches)}
    EOF
    echo ${home.activationPackage} > $out/etc/home-manager-generation
  '';

  sessionVariablesAsEnv = lib.mapAttrsToList (name: value: "${name}=${toString value}") (
    homeConfig.home.sessionVariables
  );

  baseUserland = [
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
    pkgs.dockerTools.binSh
    pkgs.dockerTools.usrBinEnv
    pkgs.dockerTools.caCertificates
  ];
in
assert lib.assertMsg (lib.all (variable: !(lib.hasInfix "$" variable)) sessionVariablesAsEnv)
  "sandbox image: a Home Manager session variable refers to another variable, and nothing expands it in the image's Env";
pkgs.dockerTools.streamLayeredImage {
  name = "sandbox";

  contents = baseUserland ++ [
    pkgs.nix
    etcFiles
  ];
  includeNixDB = true;

  extraCommands = ''
    mkdir -m 1777 tmp
    mkdir -m 0700 root

    home_files=${homeConfig.home-files}
    (cd "$home_files" && find . \( -type f -o -type l \) -printf '%P\0') |
      while IFS= read -r -d "" file; do
        mkdir -p "root/$(dirname "$file")"
        ln -s "$home_files/$file" "root/$file"
      done
    ln -s ${homeConfig.home.path} root/.nix-profile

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
    ++ sessionVariablesAsEnv;
  };
}
