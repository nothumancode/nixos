{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.rex;
  nativeRex = inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex;

  rexWithCompletions = pkgs.symlinkJoin {
    name = "rex-${nativeRex.version}";
    paths = [ nativeRex ];
    meta.mainProgram = "rex";
    nativeBuildInputs = [ pkgs.installShellFiles ];
    postBuild = ''
      installShellCompletion --cmd rex \
        --bash <(${nativeRex}/bin/rex completion bash) \
        --zsh <(${nativeRex}/bin/rex completion zsh) \
        --fish <(${nativeRex}/bin/rex completion fish)
    '';
  };

  rexViaWindowsCli = pkgs.symlinkJoin {
    name = "rex-wsl";
    paths = [
      (pkgs.writeShellScriptBin "rex" ''exec ${lib.escapeShellArg cfg.windowsCli} "$@"'')
      (pkgs.writeShellScriptBin "rex-open" ''exec ${lib.escapeShellArg cfg.windowsCli} open "$@"'')
      rexWithCompletions
    ];
    meta.mainProgram = "rex";
  };
in
{
  imports = [
    inputs.rex.homeManagerModules.default
    ./claude.nix
  ];

  options.programs.rex.windowsCli = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "WSL path to the Windows Rex executable to use instead of the native client.";
  };

  config = {
    programs.rex = {
      enable = true;
      package = if cfg.windowsCli == null then rexWithCompletions else rexViaWindowsCli;
    };

    services.rex.package = lib.mkIf (cfg.windowsCli != null) rexWithCompletions;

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
}
