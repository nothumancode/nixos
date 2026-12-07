# NixOS-WSL (nixosConfigurations.rodat). Only what is specific to this machine
# lives here; the rest comes from nixos.base (modules/base.nix).
#
# NixOS-WSL options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL
{ config, inputs, ... }:
{
  flake.nixosConfigurations.rodat = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      {
        imports = [
          inputs.nixos-wsl.nixosModules.default
          config.flake.modules.nixos.base
        ];

        nixpkgs.hostPlatform = "x86_64-linux";

        wsl.enable = true;
        wsl.defaultUser = "rodat";

        # The work network intercepts TLS with Zscaler.
        zscaler.enable = true;

        # The VM has 16 threads and 11 GiB of RAM. Nix's defaults (max-jobs = auto,
        # cores = 0) let 16 builds run at once with 16 compiler processes each, and a
        # rebuild that compiled fnox from source froze the machine. At most 4 builds
        # of 4 cores each keeps to 16 threads in all; nh (`rebuild`) and any other
        # nix command use these. Memory limits: modules/nix.nix.
        nix.settings = {
          max-jobs = 4;
          cores = 4;
        };

        # The hostname is "nixos", so nh needs the configuration name.
        programs.nh.flake = "/home/rodat/nixos#rodat";

        # The CLI controls panes in the Windows app, not the Linux server below.
        home-manager.users.rodat.programs.rex.windowsCli =
          "/mnt/c/Users/RodaT/AppData/Local/Superlogical/Rex/rex.exe";

        # This distro runs its own Rex server, separate from the one on Windows, as
        # the systemd user service `rex`. Lingering keeps it up with no one logged
        # in. 127.0.0.1:7298 is for `cns forward lf-nixos 7298` from the Mac Studio,
        # whose Tailscale serve publishes the forward on the tailnet. Anyone who
        # reaches that address gets a shell as rodat, so it stays on loopback and
        # cns grants decide who reaches it. WSL2 distros share one network stack,
        # so the port must be free in all of them.
        home-manager.users.rodat.services.rex = {
          enable = true;
          extraListen = [ "http://127.0.0.1:7298" ];
          allowAnonymous = true;
        };

        # WSL2 distros share one network stack, and the Mise distro's cns daemon
        # already listens on the default port, 47381. Each daemon has its own
        # identity and dials out to its relay, so the port only has to differ.
        home-manager.users.rodat.services.cns.port = 47382;

        # Docker Engine runs in this distro (modules/docker.nix), set up as on any NixOS
        # machine: NixOS-WSL needs no workarounds for it. Published ports reach
        # Windows on localhost, and containers resolve DNS through WSL's resolver.
        #
        # Docker Desktop on Windows is a separate engine, and Docker doesn't support
        # its WSL integration in a distro with its own engine. Keep NixOS unticked in
        # Docker Desktop's Settings > Resources > WSL integration. It integrates the
        # default WSL distro automatically, so keep that option off if NixOS becomes
        # the default. With both engines running, they can't publish the same port.
        # (NixOS-WSL's wsl.docker-desktop.enable is for using Docker Desktop instead.)

        # This value determines the NixOS release from which the default
        # settings for stateful data, like file locations and database versions
        # on your system were taken. It's perfectly fine and recommended to leave
        # this value at the release version of the first install of this system.
        # Before changing this value read the documentation for this option
        # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
        system.stateVersion = "26.05"; # Did you read the comment?
      }
    ];
  };
}
