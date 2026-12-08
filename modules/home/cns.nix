{ inputs, ... }:
{
  imports = [ inputs.capnshell.homeModules.default ];

  services.cns.enable = true;
}
