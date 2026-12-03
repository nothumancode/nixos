# direnv loads a project's environment when you cd into a directory with an
# .envrc, and unloads it when you leave. nix-direnv adds a cached `use flake`
# (and `use nix`): the dev shell is built once, kept as a GC root so
# garbage collection doesn't remove it, and reused until flake.nix or flake.lock
# change.
#
# In a project: `echo "use flake" > .envrc && direnv allow`.
{
  flake.modules.homeManager.direnv = {
    programs.direnv = {
      enable = true;
      enableBashIntegration = true;
      nix-direnv.enable = true;
      # Don't print the full list of changed variables on every cd.
      config.global.hide_env_diff = true;
    };

    # nix-direnv's per-project cache; keep it out of every repo's git status.
    programs.git.ignores = [ ".direnv/" ];
  };
}
