{
  imports = [ ../../modules/home/core.nix ];

  home.username = "root";
  home.homeDirectory = "/root";

  programs.neovim.languageTools = false;

  home.sessionVariables.IS_SANDBOX = "1";
}
