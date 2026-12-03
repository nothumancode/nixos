# Rex, the terminal multiplexer.
#
# On Linux and macOS this is the native Rex from the rex flake. On WSL, set
# programs.rex.windowsCli: `rex` and `rex-open` then run the Windows CLI through
# WSL interop and talk to the Rex server on Windows over its named pipe. Rex
# passes REX_BLOCK into WSL (via WSLENV), so commands act on the pane they were
# run from.
#
# Claude Code also gets Rex's skill and SessionStart hook. They're what
# `rex skill setup` installs, but settings.json here is managed by Home
# Manager (and on WSL that command writes to the Windows-side ~/.claude). Both
# are stubs that ask the installed rex for its current guide, so Rex upgrades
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
      onWsl = cfg.windowsCli != null;

      rex = pkgs.symlinkJoin {
        name = "rex-${lib.optionalString onWsl "wsl-"}${nativeRex.version}";
        # The native package provides the terminfo entry and SSH guard. On WSL the
        # entry points go to the Windows CLI instead; earlier paths win in
        # symlinkJoin.
        paths =
          lib.optionals onWsl [
            (pkgs.writeShellScriptBin "rex" ''exec ${lib.escapeShellArg cfg.windowsCli} "$@"'')
            (pkgs.writeShellScriptBin "rex-open" ''exec ${lib.escapeShellArg cfg.windowsCli} open "$@"'')
          ]
          ++ [ nativeRex ];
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
        example = "/mnt/c/Users/me/AppData/Local/Superlogical/Rex/rex.com";
        description = ''
          WSL only: the Windows Rex CLI (rex.com, the console-mode CLI; rex.exe is
          the GUI app) as a path inside WSL. When set, `rex` and `rex-open` run it
          so they reach the Rex server on Windows. Leave null on Linux and macOS.
        '';
      };

      config = {
        programs.rex = {
          enable = true;
          package = rex;
        };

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
                  command = "${rex}/bin/rex";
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
