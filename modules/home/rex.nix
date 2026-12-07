# Rex uses the native package except where the host selects a Windows CLI.
# The optional Linux server is independent of that choice.
#
# Claude Code also gets Rex's skill and SessionStart hook. They're what
# `rex skill setup` installs, but settings.json here is managed by Home
# Manager. Both are stubs that ask the installed rex for its current guide, so Rex upgrades
# need no change here.
{ inputs, ... }:
{
  flake.modules.homeManager.rex =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.programs.rex;
      nativeRex = inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex;

      rex = pkgs.symlinkJoin {
        name = "rex-${nativeRex.version}";
        # The native package also provides the terminfo entry and SSH guard.
        paths = [ nativeRex ];
        # services.rex starts the server with lib.getExe.
        meta.mainProgram = "rex";
        # The package ships no shell completions, so generate them.
        nativeBuildInputs = [ pkgs.installShellFiles ];
        postBuild = ''
          installShellCompletion --cmd rex \
            --bash <(${nativeRex}/bin/rex completion bash) \
            --zsh <(${nativeRex}/bin/rex completion zsh) \
            --fish <(${nativeRex}/bin/rex completion fish)
        '';
      };
    in
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      options.programs.rex.windowsCli = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "WSL path to the Windows Rex executable to use instead of the native client.";
      };

      config = {
        programs.rex = {
          enable = true;
          package =
            if cfg.windowsCli == null then
              rex
            else
              pkgs.symlinkJoin {
                name = "rex-wsl";
                paths = [
                  (pkgs.writeShellScriptBin "rex" ''exec ${lib.escapeShellArg cfg.windowsCli} "$@"'')
                  (pkgs.writeShellScriptBin "rex-open" ''exec ${lib.escapeShellArg cfg.windowsCli} open "$@"'')
                  rex # Keep the completions, terminfo and SSH guard.
                ];
                meta.mainProgram = "rex";
              };
        };

        # Upstream runs programs.rex.package by default, even for the server.
        services.rex.package = lib.mkIf (cfg.windowsCli != null) rex;

        # Let Rex add its TERM fallback without changing other SSH defaults.
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
        };

        programs.claude-code = {
          skills.rex = ''
            ---
            name: rex
            description: Use the rex CLI to manage Rex sessions, open tabs, arrange panes, run commands, inspect terminal output, and control connected Rex apps.
            metadata:
              rex-stub: "2"
            ---
            <!-- Managed by modules/home/rex.nix in ~/nixos (same content as "rex skill setup"). -->

            Run `rex __internal skill --feature-session-naming=false` and follow the guide it prints. The guide comes from
            the installed Rex CLI, so it describes the commands available in that version.

            If the command fails, the installed Rex version predates the guide. Start with
            `rex whoami --json`, then use `rex --help` and `rex COMMAND --help`.
          '';

          # Tells each session which Rex session and pane it's in. Prints nothing
          # outside Rex.
          settings.hooks.SessionStart = [
            {
              hooks = [
                {
                  type = "command";
                  command = "${cfg.package}/bin/rex";
                  args = [
                    "__internal"
                    "session-start"
                    "--agent"
                    "claude"
                    "--feature-session-naming=false"
                  ];
                  timeout = 5;
                }
              ];
            }
          ];
        };
      };
    };
}
