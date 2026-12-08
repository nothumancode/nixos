{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  claudeCode = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;

  claude-channel = pkgs.writeShellApplication {
    name = "claude-channel";
    text = ''
      channels=()
      while (( $# )) && [[ $1 != -* ]]; do
        if [[ $1 == *:* ]]; then
          channels+=("$1")
        else
          channels+=("server:$1")
        fi
        shift
      done

      if (( ''${#channels[@]} == 0 )); then
        echo "usage: claude-channel <server>... [claude options] [-- prompt]" >&2
        echo "  e.g. claude-channel webhook --resume" >&2
        exit 2
      fi

      exec ${config.programs.claude-code.finalPackage}/bin/claude \
        --dangerously-load-development-channels "''${channels[@]}" "$@"
    '';
  };

  modelDefaults = {
    model = "claude-opus-5-5";
    advisor = "fable";
    modelSettings = {
      "claude-mythos-5-2".effortLevel = "high";
      "claude-fable-5-2".effortLevel = "high";
      "claude-opus-5-5".effortLevel = "xhigh";
    };
  };
  permissionDefaults = {
    permissions.defaultMode = "auto";
    skipDangerousModePermissionPrompt = true;
  };
  behaviourDefaults = {
    awaySummaryEnabled = true;
    autoMemoryEnabled = true;
    outputStyle = "Default";
    attribution = false;
    channelsEnabled = true;
  };
  tuiDefaults = {
    tui = "fullscreen";
    theme = "auto";
    spinnerTipsEnabled = false;
    showThinkingSummaries = true;
    showTurnDuration = true;
    terminalProgressBarEnabled = true;
    copyOnSelect = true;
    autoScrollEnabled = true;
    bashEditDiffEnabled = true;
  };
  pluginDefaults = {
    extraKnownMarketplaces = {
      "claude-mods".source = {
        source = "git";
        url = "https://github.com/thehumanworks/claude-mods.git";
      };
      "nothumancode".source = {
        source = "git";
        url = "https://github.com/nothumancode/agents.git";
      };
      "pydantic/skills".source = {
        source = "git";
        url = "https://github.com/pydantic/skills.git";
      };
    };
    enabledPlugins = {
      "turn-stats@claude-mods" = true;
      "lean-code@nothumancode" = true;
      "images@nothumancode" = true;
      "logfire@claude-plugins-official" = true;
      "logfire@pydantic-skills" = true;
    };
  };
  cachingDefaults = {
    promptCacheTtl = "1h";
    subagentPromptCacheTtl = "1h";
  };
  compactionDefaults = {
    env.CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS = "150000";
    autoCompactEnabled = true;
    autoCompactWindow = 400000;
    idleCompaction = true;
    precomputeCompactionEnabled = true;
  };
in
{
  programs.mcp = {
    enable = true;
    servers.radius = {
      url = "https://radius.pi.dev/mcp";
      headers.authorization = "Bearer \${RADIUS_API_KEY}";
    };
    servers.logfire = {
      url = "https://logfire-eu.pydantic.dev/mcp";
      headers.authorization = "Bearer \${LOGFIRE_TOKEN}";
    };
  };

  home.packages = [ claude-channel ];

  programs.claude-code = {
    enable = true;
    package = claudeCode;
    enableMcpIntegration = true;
    settings = lib.mkMerge [
      modelDefaults
      permissionDefaults
      behaviourDefaults
      tuiDefaults
      pluginDefaults
      cachingDefaults
      compactionDefaults
    ];
    skills.brief-me = "${inputs.agent-skills}/skills/brief-me";
  };
}
