{ pkgs, ... }:
{
  programs.npm = {
    enable = true;
    package = pkgs.nodejs_24;
    settings = {
      "@engineering:registry" = "https://npm.leadforensics.ghe.com/Engineering";
      "//npm.leadforensics.ghe.com/:_authToken" = "\${GHE_NPM_TOKEN?}";
    };
  };
}
