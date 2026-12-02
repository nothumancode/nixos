{ lib, pkgs, ... }:
let
  # Use the desktop-enabled GNU daemon. The CLI bundle's static helper
  # is intended for headless guests.
  tools = pkgs.stdenvNoCC.mkDerivation {
    pname = "cua-space-tools";
    version = "0.31.9";
    src = pkgs.fetchurl {
      url = "https://github.com/trycua/cua/releases/download/cua-sdk-v0.31.9/cua-cli-0.31.9-linux-arm64.tar.gz";
      sha256 = "1b80bc5c90e05d0f438183decd7c745fab0cfda353757ca1b4755b2ae55eeeaf";
    };
    daemon = pkgs.fetchurl {
      url = "https://github.com/trycua/cua/releases/download/cua-spacesd-v0.18.0/cua-spacesd-aarch64-unknown-linux-gnu";
      sha256 = "9403422de87d6c860dee261b43f70a948ff930c996113e8de188eb9ac5458ac0";
    };
    sourceRoot = ".";
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.libx11 pkgs.libxi pkgs.libxkbcommon ];
    installPhase = ''
      install -Dm755 cua $out/bin/cua
      install -Dm755 "$daemon" $out/bin/cua-spacesd
    '';
  };
  python = pkgs.python3.withPackages (ps: [ ps.pyyaml ]);
in
{
  # The host creates a per-Space NoCloud seed. Read only the token and
  # public SSH keys at boot. They never become part of the Nix store.
  fileSystems."/run/cua-seed" = {
    device = "/dev/disk/by-label/CIDATA";
    fsType = "iso9660";
    options = [ "ro" "nodev" "nosuid" "noexec" "mode=0400" "dmode=0500" ];
  };
  systemd.services.cua-seed = {
    description = "Read the local Cua Space identity";
    unitConfig.RequiresMountsFor = "/run/cua-seed";
    before = [ "cua-spacesd.service" "sshd.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      UMask = "0077";
      ExecStart = "${python}/bin/python3 ${./read-seed.py}";
    };
  };

  environment.systemPackages = with pkgs; [
    tools chromium ffmpeg xclip xdotool xrandr wmctrl
  ];
  # Spaces clients can request bash by this conventional absolute path.
  systemd.tmpfiles.rules = [
    "L+ /bin/bash - - - - /run/current-system/sw/bin/bash"
    "d /volume 0755 rodat users -"
  ];
  services.udev.extraRules = ''
    SUBSYSTEM=="block", ENV{ID_SERIAL}=="cuabulk", OWNER="rodat", MODE="0600"
  '';
  networking.firewall.allowedTCPPorts = [ 3211 ];

  systemd.services.cua-volume-helper = {
    description = "Mount Cua Volume for the desktop user";
    wantedBy = [ "multi-user.target" ];
    before = [ "cua-spacesd.service" ];
    serviceConfig = {
      ExecStart = "${tools}/bin/cua-spacesd volume-helper --allow-uid 1000";
      Restart = "on-failure";
    };
  };
  systemd.services.cua-spacesd = {
    description = "Cua Spaces desktop and shell";
    wantedBy = [ "multi-user.target" ];
    requires = [ "cua-seed.service" ];
    wants = [ "display-manager.service" "user@1000.service" ];
    after = [ "cua-seed.service" "display-manager.service" "user@1000.service" "network.target" ];
    environment = {
      HOME = "/home/rodat";
      PATH = lib.mkForce "/run/wrappers/bin:/etc/profiles/per-user/rodat/bin:/run/current-system/sw/bin";
      DISPLAY = ":0";
      XAUTHORITY = "/home/rodat/.Xauthority";
      XDG_RUNTIME_DIR = "/run/user/1000";
      DBUS_SESSION_BUS_ADDRESS = "unix:path=/run/user/1000/bus";
      CUA_ENV_ALLOW_ANONYMOUS = "0";
      CUA_ENV_AWAIT_TOKEN_FILE = "1";
      CUA_ENV_TOKEN_FILE = "%d/env-token";
    };
    # LightDM is active before X11 accepts clients. Starting the daemon
    # during that interval leaves the Space in headless mode until restart.
    preStart = ''
      until ${pkgs.xset}/bin/xset q >/dev/null 2>&1; do
        ${pkgs.coreutils}/bin/sleep 0.2
      done
    '';
    serviceConfig = {
      User = "rodat";
      WorkingDirectory = "/home/rodat";
      LoadCredential = "env-token:/run/cua/env-token";
      # Match the capabilities of the upstream VM service for run-as requests.
      AmbientCapabilities = [ "CAP_SETUID" "CAP_SETGID" "CAP_KILL" ];
      ExecStart = "${tools}/bin/cua-spacesd";
      Restart = "always";
      RestartSec = 2;
    };
  };
}
