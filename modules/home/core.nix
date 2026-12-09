{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  runtimesAndPackageManagers = [
    "python[0-9.]*"
    "pip[0-9.]*"
    "uvx?"
    "pipx"
    "poetry"
    "conda"
    "node"
    "npm"
    "npx"
    "pnpm"
    "pnpx"
    "yarn"
    "corepack"
    "bunx?"
    "deno"
    "ruby"
    "gem"
    "bundle"
    "perl"
    "php"
    "composer"
    "java"
    "javac"
    "go"
    "cargo"
    "rustc"
    "rustup"
    "lua(jit)?"
    "luarocks"
    "ghci?"
    "cabal"
    "stack"
    "dotnet"
    "erl"
    "elixir"
    "julia"
    "Rscript"
  ];
in
{
  imports = [
    ./gh.nix
    ./micro
  ];

  home.packages = [
    agents.claude-code
    agents.pi
    pkgs.ripgrep
    pkgs.fd
    pkgs.jq
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };
  programs.git.ignores = [ ".direnv/" ];

  home.shellAliases = {
    ll = "ls -la";
    gs = "git status";
    gd = "git diff";
  };
  programs.bash = {
    enable = true;
    historyControl = [
      "ignoreboth"
      "erasedups"
    ];
  };
  programs.zsh.enable = true;

  manual.manpages.enable = false;
  programs.man.enable = false;
  xdg.mime.enable = false;

  home.extraProfileCommands = ''
    onPath=$(ls "$out/bin" | grep -xE '${lib.concatStringsSep "|" runtimesAndPackageManagers}' || true)
    if [ -n "$onPath" ]; then
      echo "Language runtimes and package managers belong in a project's dev shell, not on PATH:" $onPath >&2
      exit 1
    fi
  '';

  home.stateVersion = "26.05";
}
