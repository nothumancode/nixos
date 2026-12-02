{ modulesPath, ... }:
{
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"
    ../../modules/nixos
    ./cua.nix
  ];

  nixpkgs.hostPlatform = "aarch64-linux";
  networking.hostName = "spaces-nixos-01";

  boot.initrd.availableKernelModules = [ "virtio_pci" "virtio_blk" "virtio_scsi" "xhci_pci" ];
  boot.kernelParams = [ "console=tty1" "console=ttyAMA0,115200n8" ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = false;
  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/NIXOS_EFI";
    fsType = "vfat";
    options = [ "umask=0077" ];
  };

  users.users.rodat = {
    uid = 1000;
    linger = true;
    extraGroups = [ "video" "audio" "render" ];
  };
  security.sudo.extraRules = [{
    users = [ "rodat" ];
    commands = [{ command = "ALL"; options = [ "NOPASSWD" ]; }];
  }];
  services.openssh = {
    enable = true;
    settings = { PermitRootLogin = "no"; PasswordAuthentication = false; KbdInteractiveAuthentication = false; };
    authorizedKeysFiles = [ "/run/cua-ssh/%u" ];
  };

  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;
    desktopManager.xfce.enable = true;
  };
  services.displayManager = {
    autoLogin = { enable = true; user = "rodat"; };
    defaultSession = "xfce";
  };
  services.pipewire = { enable = true; pulse.enable = true; };
  system.stateVersion = "26.11";
}
