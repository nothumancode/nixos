# The Beelink (nixosConfigurations.beelink), a NixOS desktop whose user is
# tomas, not rodat; rodat keeps a plain second account here. Only what is
# specific to this machine lives here; the rest
# comes from nixos.base (modules/base.nix), Home Manager's homeManager.machine
# included.
#
# _hardware.nix is the machine's /etc/nixos/hardware-configuration.nix. The
# settings below come from its previous configuration (~/.config/nixos on the
# machine), without SOPS, whose secrets move to fnox.
{
  config,
  inputs,
  lib,
  ...
}:
{
  flake.nixosConfigurations.beelink = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      (
        { pkgs, ... }:
        {
          imports = [
            ./_hardware.nix
            config.flake.modules.nixos.base
          ];

          nixpkgs.hostPlatform = "x86_64-linux";

          networking.hostName = "nixos";
          boot.loader.systemd-boot.enable = true;
          boot.loader.efi.canTouchEfiVariables = true;

          # UID 1000 and /home/tomas already exist; NixOS keeps both.
          user = "tomas";
          users.users.tomas = {
            uid = 1000;
            # Keeps the Rex server (below) up with no one logged in.
            linger = true;
            extraGroups = [
              "networkmanager"
              "tss" # Setec uses the kernel TPM resource manager (/dev/tpmrm0).
            ];
          };
          # A second account, from the previous configuration, kept as it is
          # (UID 1001, /home/rodat). It gets no Home Manager and no sudo.
          users.users.rodat = {
            isNormalUser = true;
            uid = 1001;
            extraGroups = [ "networkmanager" ];
          };

          # The configuration isn't named after the hostname, so nh needs its
          # name.
          programs.nh.flake = "/home/tomas/nixos#beelink";

          time.timeZone = "Europe/London";
          i18n.defaultLocale = "en_GB.UTF-8";
          console.keyMap = "uk";

          networking.networkmanager.enable = true;
          networking.networkmanager.wifi.powersave = false;
          services.openssh.enable = true;
          services.tailscale = {
            enable = true;
            openFirewall = true;
            extraSetFlags = [ "--ssh" ];
          };

          # Rex runs its own server here, the systemd user service `rex`.
          # rex-http bridges its socket to plain HTTP for the home LAN,
          # http://192.168.1.66:7297, which the WSL work computer also forwards a
          # port to. Rex sees every caller as tomas over the socket, so whoever
          # reaches the port gets a full shell here: socat accepts 192.168.1.0/24
          # only, and the firewall opens the port on the LAN interfaces only,
          # never tailscale0. A bridge rather than services.rex.extraListen, so
          # turning it on or off never restarts Rex and its sessions.
          home-manager.users.tomas = {
            services.rex.enable = true;
            systemd.user.services.rex-http = {
              Unit = {
                Description = "Rex plain-HTTP bridge for the LAN";
                After = [ "rex.service" ];
              };
              Service = {
                ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:7297,reuseaddr,fork,range=192.168.1.0/24 UNIX-CONNECT:%t/rex/server.sock";
                Restart = "always";
                RestartSec = "2s";
              };
              Install.WantedBy = [ "default.target" ];
            };
          };
          networking.firewall.interfaces.wlp1s0.allowedTCPPorts = [ 7297 ];
          networking.firewall.interfaces.eno1.allowedTCPPorts = [ 7297 ];

          # Keep the machine reachable: no suspend or hibernate, lid closed or not.
          systemd.sleep.settings.Sleep = {
            AllowSuspend = false;
            AllowHibernation = false;
            AllowSuspendThenHibernate = false;
            AllowHybridSleep = false;
          };
          services.logind.settings.Login.HandleLidSwitch = "ignore";

          hardware.bluetooth.enable = true;
          security.tpm2.enable = true;
          security.rtkit.enable = true;
          services.printing.enable = true;
          services.pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
          };

          # GNOME Keyring provides the Secret Service; gpg-agent stays the SSH agent.
          services.gnome.gnome-keyring.enable = true;
          services.gnome.gcr-ssh-agent.enable = false;
          programs.gnupg.agent = {
            enable = true;
            enableSSHSupport = true;
          };

          # Hyprland is optional: boot to a text login, not graphical.target.
          programs.hyprland = {
            enable = true;
            withUWSM = true;
          };
          systemd.defaultUnit = lib.mkForce "multi-user.target";

          # 13 GiB of RAM: one build at a time (daemon memory limits in modules/nix.nix).
          nix.settings.max-jobs = 1;
          nix.settings.cores = 2;
          zramSwap.enable = true;

          # The NixOS release first installed here; never change it.
          system.stateVersion = "26.05";
        }
      )
    ];
  };
}
