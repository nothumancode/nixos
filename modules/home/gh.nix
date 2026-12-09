{ lib, pkgs, ... }:
let
  accounts = {
    "github.com" = {
      name = "Tomas Roda";
      email = "rodat.dev@proton.me";
    };
    "leadforensics.ghe.com" = {
      name = "Tomas Roda";
      email = "rodat@leadforensics.com";
    };
  };
  defaultHost = "github.com";

  hosts = lib.attrNames accounts;

  remotePatterns = host: [
    "https://${host}/**"
    "git@${host}:*/**"
    "ssh://git@${host}/**"
  ];
in
{
  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
    gitCredentialHelper = {
      enable = true;
      hosts = map (host: "https://${host}") hosts ++ [ "https://gist.github.com" ];
    };
  };

  programs.git = {
    enable = true;
    package = pkgs.gitMinimal;
    settings = {
      user = { inherit (accounts.${defaultHost}) name email; };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      pull.rebase = true;
      rebase.autoStash = true;
      rebase.updateRefs = true;
      fetch.prune = true;
      diff.algorithm = "histogram";
      diff.colorMoved = "default";
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
      branch.sort = "-committerdate";
      tag.sort = "version:refname";
    };
    includes = lib.concatMap (
      host:
      map (pattern: {
        condition = "hasconfig:remote.*.url:${pattern}";
        contents.user = { inherit (accounts.${host}) name email; };
      }) (remotePatterns host)
    ) hosts;
  };
}
