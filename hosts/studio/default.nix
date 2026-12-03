# Mac Studio (darwinConfigurations.studio). Only what is specific to this machine
# lives here; the rest comes from modules/darwin.
{
  imports = [ ../../modules/darwin ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  # nh would otherwise build the configuration named after the hostname.
  programs.nh.flake = "/Users/rodat/nixos#studio";
}
