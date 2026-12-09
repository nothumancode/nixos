{
  imports = [
    ../../modules/home/core.nix
    ../../modules/home/micro
  ];

  home.username = "root";
  home.homeDirectory = "/root";

  programs.micro.languageTools = false;

  home.sessionVariables.IS_SANDBOX = "1";
}
