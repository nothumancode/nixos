# Nix itself. NixOS and nix-darwin manage the daemon and /etc/nix/nix.conf, so
# the Macs run the Nix from the official installer, not Determinate Nix. On
# other Linux the distribution's Nix runs the daemon, and Home Manager only
# writes the user's nix.conf. Binary caches: binary-caches/.
let
  settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Agents edit ~/nixos all the time, so every nix command there would warn
    # that the tree is dirty.
    warn-dirty = false;
  };

  # NixOS hosts and Macs alike. Home Manager uses the system's nixpkgs there
  # (useGlobalPkgs, user.nix).
  system = {
    nix.settings = settings;
    nixpkgs.config.allowUnfree = true;
  };
in
{
  flake.modules.nixos.base = {
    imports = [ system ];

    # Builds run inside nix-daemon.service, so its limits keep a heavy build
    # from taking the machine down with it. Past MemoryHigh the kernel throttles
    # the builds and reclaims their memory; at MemoryMax it kills a build (which
    # then fails) instead of the whole system thrashing. Percentages are of the
    # RAM the machine has (on WSL, the VM's). Evaluation, which nh runs as the
    # user, isn't counted here. How many builds run at once is per host
    # (hosts/*).
    systemd.services.nix-daemon.serviceConfig = {
      MemoryHigh = "60%";
      MemoryMax = "75%";
    };
    # Builders give way to interactive programs when the CPU is busy.
    nix.daemonCPUSchedPolicy = "batch";
  };

  flake.modules.darwin.base = system;

  # Writes ~/.config/nix/nix.conf. The package only validates the file; the
  # distribution's Nix install keeps running the daemon.
  flake.modules.homeManager.standalone =
    { pkgs, ... }:
    {
      nix = {
        package = pkgs.nix;
        inherit settings;
      };
    };
}
