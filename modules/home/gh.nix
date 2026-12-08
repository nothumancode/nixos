# GitHub CLI and git, with one identity per GitHub host.
#
# Git picks the identity from the repo's remote URL (`hasconfig:remote.*.url`),
# so clones from leadforensics.ghe.com commit as the work account. Repos with no
# matching remote (e.g. a fresh `git init`) fall back to `defaultHost`.
#
# Tokens are deliberately not managed here: anything in Nix ends up in the
# world-readable store, and a Nix-owned hosts.yml would be read-only, which
# breaks `gh auth login`. Log in once per host instead:
#   gh auth login --hostname github.com
#   gh auth login --hostname leadforensics.ghe.com
{
  flake.modules.homeManager.gh =
    { lib, ... }:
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

      # HTTPS, scp-style SSH and ssh:// forms of a remote on `host`.
      remotePatterns = host: [
        "https://${host}/**"
        "git@${host}:*/**"
        "ssh://git@${host}/**"
      ];
    in
    {
      programs.gh = {
        enable = true;
        # SSH is unreliable behind the Zscaler proxy; HTTPS goes through gh's
        # credential helper below.
        settings.git_protocol = "https";
        gitCredentialHelper = {
          enable = true;
          hosts = map (host: "https://${host}") hosts ++ [ "https://gist.github.com" ];
        };
      };

      programs.git = {
        enable = true;
        settings = {
          user = { inherit (accounts.${defaultHost}) name email; };
          init.defaultBranch = "main";
          # A new branch's first `git push` sets its upstream (agents push
          # worktree branches without -u).
          push.autoSetupRemote = true;
          # `git pull` rebases local commits instead of asking how to reconcile
          # (or merging); uncommitted changes are stashed around a rebase, and
          # branches stacked on the rebased one move with it.
          pull.rebase = true;
          rebase.autoStash = true;
          rebase.updateRefs = true;
          # Remote branches deleted upstream go on fetch.
          fetch.prune = true;
          # Diffs that follow moved code and conflicts that show the base.
          diff.algorithm = "histogram";
          diff.colorMoved = "default";
          merge.conflictStyle = "zdiff3";
          # Resolve a conflict once; replay the resolution when it comes back.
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
    };
}
