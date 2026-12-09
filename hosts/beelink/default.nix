{ lib, ... }:
{
  imports = [ ./hardware.nix ];

  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "nixos";
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  host.user = "tomas";
  users.users.tomas = {
    uid = 1000;
    linger = true;
    extraGroups = [
      "networkmanager"
      "tss"
    ];
  };
  users.users.rodat = {
    isNormalUser = true;
    uid = 1001;
    extraGroups = [ "networkmanager" ];
  };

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

  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };
  systemd.defaultUnit = lib.mkForce "multi-user.target";

  nix.settings.max-jobs = 1;
  nix.settings.cores = 2;
  zramSwap.enable = true;

  system.stateVersion = "26.05";
}
